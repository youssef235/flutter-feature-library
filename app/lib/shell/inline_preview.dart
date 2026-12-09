import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import 'embed_frame.dart';
import 'embed_route.dart';
import 'phone_frame.dart';

/// Test seam: how the preview frame is built. Null in the app, which then
/// uses the iframe ([buildEmbedFrame]).
class PreviewHost {
  PreviewHost._();

  static Widget Function(
    BuildContext context,
    String templateId,
    int attempt,
    void Function(String event) onEvent,
  )?
  frameBuilder;

  /// Pages at least this wide show the preview beside the details; narrower
  /// pages show it below the details card.
  static const double sideBySideMinWidth = 1100;

  /// How long the page waits for the preview to say it is ready.
  static Duration loadTimeout = const Duration(seconds: 25);

  /// After this long with no "ready" the panel says the first load is slow.
  static Duration slowHintAfter = const Duration(seconds: 5);
}

/// The phone with the preview inside it. The preview is an iframe that makes
/// its own session; this widget only waits for "ready", shows a loading
/// state, and offers a retry when the preview failed or never answered. It
/// holds no token and passes none.
class EmbeddedPreviewPanel extends StatefulWidget {
  const EmbeddedPreviewPanel({
    super.key,
    required this.templateId,
    this.features,
    this.look = const {},
    this.appId,
    this.lazy = false,
  });

  final String templateId;

  /// The features the owner selected; the iframe shows only their tabs.
  /// Null shows the whole template.
  final List<String>? features;

  /// The app's own colors and mode, so the preview looks like the app the
  /// owner built rather than the bare template.
  final Map<String, String> look;

  /// The owner's own app. The preview signs in as a customer of it, so it
  /// shows that app's real name, catalog and look, not the template's
  /// sample data. Null previews the bare template.
  final String? appId;

  /// Below the details the page scrolls: the iframe (and its session) only
  /// start once the panel has come into view.
  final bool lazy;

  @override
  State<EmbeddedPreviewPanel> createState() => _EmbeddedPreviewPanelState();
}

enum _Phase { loading, ready, failed }

class _EmbeddedPreviewPanelState extends State<EmbeddedPreviewPanel> {
  _Phase _phase = _Phase.loading;
  int _attempt = 0;
  Timer? _timer;
  Timer? _slowTimer;
  bool _timedOut = false;
  bool _slow = false;
  bool _started = false;
  ScrollPosition? _position;

  @override
  void initState() {
    super.initState();
    if (!widget.lazy) {
      _started = true;
      _arm();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _position?.removeListener(_checkVisible);
    _position = Scrollable.maybeOf(context)?.position
      ?..addListener(_checkVisible);
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkVisible());
  }

  void _checkVisible() {
    if (!mounted || _started) return;
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached) return;
    final top = box.localToGlobal(Offset.zero).dy;
    if (top < MediaQuery.sizeOf(context).height) {
      _position?.removeListener(_checkVisible);
      setState(() => _started = true);
      _arm();
    }
  }

  void _arm() {
    _timer?.cancel();
    // A cold preview takes a while; say so instead of a silent spinner.
    _slowTimer?.cancel();
    _slowTimer = Timer(PreviewHost.slowHintAfter, () {
      if (!mounted || _phase != _Phase.loading) return;
      setState(() => _slow = true);
    });
    _timer = Timer(PreviewHost.loadTimeout, () {
      if (!mounted || _phase == _Phase.ready) return;
      setState(() {
        _phase = _Phase.failed;
        _timedOut = true;
      });
    });
  }

  @override
  void dispose() {
    _position?.removeListener(_checkVisible);
    _timer?.cancel();
    _slowTimer?.cancel();
    super.dispose();
  }

  void _onEvent(String event) {
    if (!mounted) return;
    if (event == EmbedMessage.ready) {
      _timer?.cancel();
      setState(() => _phase = _Phase.ready);
    } else if (event == EmbedMessage.failed) {
      // The frame shows its own failure and retry; stop waiting for it.
      _timer?.cancel();
      setState(() => _phase = _Phase.ready);
    } else if (event == EmbedMessage.openProducts) {
      // The owner pressed the empty store's button: leave the preview and
      // open the page where the store's first product is added.
      final appId = widget.appId;
      if (appId == null) return;
      Navigator.of(
        context,
      ).pushReplacementNamed('/apps/${Uri.encodeComponent(appId)}/products');
    }
  }

  void _retry() {
    setState(() {
      _attempt++;
      _phase = _Phase.loading;
      _timedOut = false;
    });
    _arm();
  }

  @override
  Widget build(BuildContext context) {
    final build = PreviewHost.frameBuilder ?? _defaultFrame;
    return LayoutBuilder(
      builder: (context, c) {
        final h = (c.hasBoundedHeight ? c.maxHeight - 40 : 900.0).clamp(
          420.0,
          1200.0,
        );
        final scale = (h / (PhoneFrame.screenHeight + 20)).clamp(0.5, 1.0);
        const screen = Size(PhoneFrame.screenWidth, PhoneFrame.screenHeight);
        return Directionality(
          textDirection: TextDirection.rtl,
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: SizedBox(
                key: const Key('preview.inline'),
                width: (PhoneFrame.screenWidth + 20) * scale,
                height: (PhoneFrame.screenHeight + 20) * scale,
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: PhoneDevice(
                    screen: screen,
                    child: Stack(
                      children: [
                        Positioned.fill(
                          child: (_phase == _Phase.failed || !_started)
                              ? const SizedBox.shrink()
                              : build(
                                  context,
                                  widget.templateId,
                                  _attempt,
                                  _onEvent,
                                ),
                        ),
                        if (_phase == _Phase.loading)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: ColoredBox(
                                color: Color(0xFFFFFFFF),
                                child: Center(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 18,
                                    ),
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const SizedBox(
                                          width: 28,
                                          height: 28,
                                          child: CircularProgressIndicator(
                                            key: Key('preview.loading'),
                                            strokeWidth: 3,
                                          ),
                                        ),
                                        const SizedBox(height: 14),
                                        const Text(
                                          'بنحمل معاينة تطبيقك…',
                                          textAlign: TextAlign.center,
                                          style: TextStyle(
                                            color: Color(0xFF111827),
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            decoration: TextDecoration.none,
                                          ),
                                        ),
                                        if (_slow) ...[
                                          const SizedBox(height: 6),
                                          const Text(
                                            'أول تحميل بياخد شوية ثواني. سيب الصفحة زي ما هي.',
                                            key: Key('preview.loading.slow'),
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: Color(0xFF6B7280),
                                              fontSize: 12,
                                              height: 1.6,
                                              decoration: TextDecoration.none,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        if (_phase == _Phase.failed)
                          Positioned.fill(
                            child: ColoredBox(
                              color: const Color(0xFFFFFFFF),
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Text(
                                        'تعذّر تحميل المعاينة',
                                        key: Key('preview.failed'),
                                        style: TextStyle(
                                          color: Color(0xFF111827),
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                          decoration: TextDecoration.none,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        _timedOut
                                            ? 'المعاينة اتأخرت في التحميل'
                                            : 'حصل خطأ أثناء التحميل',
                                        style: const TextStyle(
                                          color: Color(0xFF4B5563),
                                          fontSize: 12.5,
                                          decoration: TextDecoration.none,
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      Material(
                                        color: const Color(0x00000000),
                                        child: OutlinedButton(
                                          key: const Key('preview.retry'),
                                          onPressed: _retry,
                                          child: const Text('إعادة المحاولة'),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _defaultFrame(
    BuildContext context,
    String templateId,
    int attempt,
    void Function(String) onEvent,
  ) => buildEmbedFrame(
    templateId,
    attempt,
    onEvent,
    features: widget.features,
    look: widget.look,
    appId: widget.appId,
  );
}

/// Shown for a template that has no preview.
class NoPreviewNote extends StatelessWidget {
  const NoPreviewNote({super.key});

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 12),
    child: Text(
      'مفيش معاينة لهذا النوع من التطبيقات',
      key: Key('preview.none'),
      style: TextStyle(color: Color(0xFF8D97B4), fontSize: 12.5),
    ),
  );
}

/// The deep link `/preview/<template>`: the same panel on its own page.
class EmbeddedPreviewPage extends StatelessWidget {
  const EmbeddedPreviewPage({super.key, required this.templateId});

  final String templateId;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Material(
      color: Midnight.bg,
      child: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            children: [
              TextButton.icon(
                key: const Key('preview.close'),
                onPressed: () => Navigator.of(context).maybePop(),
                icon: const Icon(Icons.close_rounded, size: 18),
                label: const Text('إغلاق المعاينة'),
              ),
              EmbeddedPreviewPanel(templateId: templateId),
            ],
          ),
        ),
      ),
    ),
  );
}
