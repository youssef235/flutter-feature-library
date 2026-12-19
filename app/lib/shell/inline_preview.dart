import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../ui/pui.dart';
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

  /// How long the panel waits before each automatic retry when the preview
  /// never said it was ready. A preview is only as good as the API behind it,
  /// and a restarting server comes back in seconds: the panel retries on its
  /// own instead of handing the owner a button to press.
  static List<Duration> autoRetryDelays = const [
    Duration(seconds: 1),
    Duration(seconds: 2),
    Duration(seconds: 4),
    Duration(seconds: 6),
  ];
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
    this.loginScreens = false,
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

  /// The app's own sign-in screens (`?screen=login`) instead of a signed-in
  /// preview customer: what the owner's customers see before they sign in.
  /// A different address is a different frame, so flipping this reloads.
  final bool loginScreens;

  @override
  State<EmbeddedPreviewPanel> createState() => _EmbeddedPreviewPanelState();
}

enum _Phase { loading, ready, failed }

class _EmbeddedPreviewPanelState extends State<EmbeddedPreviewPanel> {
  _Phase _phase = _Phase.loading;
  int _attempt = 0;
  Timer? _timer;
  Timer? _slowTimer;
  bool _slow = false;

  /// How many automatic retries this panel has already spent.
  int _autoRetries = 0;

  /// True while a retry is scheduled: the panel says the server is not
  /// answering instead of showing the slow-first-load hint.
  bool _recovering = false;
  Timer? _retryTimer;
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
      _recover();
    });
  }

  @override
  void dispose() {
    _position?.removeListener(_checkVisible);
    _timer?.cancel();
    _slowTimer?.cancel();
    _retryTimer?.cancel();
    super.dispose();
  }

  void _onEvent(String event) {
    if (!mounted) return;
    if (event == EmbedMessage.ready) {
      _timer?.cancel();
      setState(() => _phase = _Phase.ready);
    } else if (event == EmbedMessage.failed) {
      // The frame could not build itself: most often the API behind it did
      // not answer. Retry on our own before saying anything to the owner.
      _recover();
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
    _retryTimer?.cancel();
    setState(() {
      _attempt++;
      _phase = _Phase.loading;
      _recovering = false;
    });
    _arm();
  }

  /// One automatic attempt at recovery: a fresh iframe after a short pause.
  /// Only when those are spent does the panel say the preview failed, so a
  /// server that is restarting never reaches the owner as an error with a
  /// button.
  void _recover() {
    if (!mounted) return;
    _timer?.cancel();
    _slowTimer?.cancel();
    if (_autoRetries >= PreviewHost.autoRetryDelays.length) {
      setState(() {
        _phase = _Phase.failed;
        _recovering = false;
      });
      return;
    }
    final wait = PreviewHost.autoRetryDelays[_autoRetries];
    _autoRetries++;
    setState(() {
      _phase = _Phase.loading;
      _recovering = true;
    });
    _retryTimer?.cancel();
    _retryTimer = Timer(wait, () {
      if (!mounted) return;
      setState(() {
        _attempt++;
        _recovering = false;
      });
      _arm();
    });
  }

  /// The frame widget itself, kept across rebuilds of this panel. Building it
  /// again on every rebuild handed the frame a new widget for the same
  /// attempt, and the frame is the thing that opens the preview session: one
  /// widget per attempt, so a rebuild of the page never restarts a preview.
  Widget? _frame;
  int _frameAttempt = -1;
  String? _frameSignature;

  /// Everything the frame's address is made of: the template, the owner's app,
  /// the chosen features and the app's own look. The frame reads its address
  /// once, when it is created, so any change here is a different app and has
  /// to build a new frame instead of reusing the one on screen.
  static String _signatureOf(EmbeddedPreviewPanel p) {
    final look = p.look.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return [
      p.templateId,
      p.appId ?? '',
      (p.features ?? const <String>[]).join(','),
      for (final e in look) '${e.key}=${e.value}',
    ].join('|');
  }

  @override
  void didUpdateWidget(covariant EmbeddedPreviewPanel old) {
    super.didUpdateWidget(old);
    if (_signatureOf(old) == _signatureOf(widget)) return;
    // Another app, template, feature set or look: this panel is now a
    // different app's preview. The frame only ever read its address when it
    // was created, so keeping it left the previous app's shell on screen
    // under the new app's name (a store app drew the bookings home). Load
    // again, with the same loading and retry states a first load gets.
    _autoRetries = 0;
    _attempt++;
    _phase = _Phase.loading;
    _recovering = false;
    _slow = false;
    _frame = null;
    if (_started) _arm();
  }

  Widget _frameFor(BuildContext context) {
    final signature = _signatureOf(widget);
    final same = _frame != null &&
        _frameAttempt == _attempt &&
        _frameSignature == signature;
    if (same) return _frame!;
    final build = PreviewHost.frameBuilder ?? _defaultFrame;
    _frame = build(context, widget.templateId, _attempt, _onEvent);
    _frameAttempt = _attempt;
    _frameSignature = signature;
    return _frame!;
  }

  @override
  Widget build(BuildContext context) {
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
                              : _frameFor(context),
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
                                        Text(
                                          _recovering
                                              ? 'السيرفر مش بيرد دلوقتي، بنحاول تاني…'
                                              : 'بنحمل معاينة تطبيقك…',
                                          key: const Key('preview.loading.text'),
                                          textAlign: TextAlign.center,
                                          style: const TextStyle(
                                            color: Color(0xFF111827),
                                            fontFamily: Pui.font,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            decoration: TextDecoration.none,
                                          ),
                                        ),
                                        if (_slow && !_recovering) ...[
                                          const SizedBox(height: 6),
                                          const Text(
                                            'أول تحميل بياخد شوية ثواني. سيب الصفحة زي ما هي.',
                                            key: Key('preview.loading.slow'),
                                            textAlign: TextAlign.center,
                                            style: TextStyle(
                                              color: Color(0xFF6B7280),
                                              fontFamily: Pui.font,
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
                                          fontFamily: Pui.font,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w800,
                                          decoration: TextDecoration.none,
                                        ),
                                      ),
                                      const SizedBox(height: 8),
                                      const Text(
                                        'المعاينة محتاجة جلسة التطبيق من السيرفر، '
                                        'ولسه ماجتش. جرّب كمان شوية.',
                                        key: Key('preview.failed.reason'),
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: Color(0xFF4B5563),
                                          fontFamily: Pui.font,
                                          fontSize: 12.5,
                                          height: 1.6,
                                          decoration: TextDecoration.none,
                                        ),
                                      ),
                                      const SizedBox(height: 14),
                                      Material(
                                        color: const Color(0x00000000),
                                        child: OutlinedButton(
                                          key: const Key('preview.retry'),
                                          onPressed: _retry,
                                          child: const Text(
                                            'إعادة المحاولة',
                                            style: TextStyle(
                                              fontFamily: Pui.font,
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
    authPreview: widget.loginScreens,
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
