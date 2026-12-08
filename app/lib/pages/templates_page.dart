import '../apps_store.dart';
import '../ui/dash/shell.dart' show dashDigits;
import '../ui/pui.dart';

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:material_ui/material_ui.dart';

import 'labels.dart';

class TemplateStep extends StatefulWidget {
  const TemplateStep({
    super.key,
    required this.selected,
    required this.onPick,
    required this.onContinue,
    this.showHeader = true,
  });

  final AppTemplate? selected;
  final ValueChanged<AppTemplate> onPick;

  /// «متابعة إلى المكونات»: the same step forward the header asks for.
  final VoidCallback onContinue;

  /// The dashboard already draws the title, the step bar and its own next
  /// button, so the same wheel is embedded there without this step's header
  /// and summary bar.
  final bool showHeader;

  @override
  State<TemplateStep> createState() => _TemplateStepState();
}

/// The template wheel: one card in the middle at full size, the neighbours
/// turned away in depth either side, and a swipe that brings the next card to
/// the centre. Whatever sits in the centre is the chosen template, so the
/// wheel is the picker and the card's own button repeats it.
class _TemplateStepState extends State<TemplateStep> {
  /// Every real template. The blank start is a button under the wheel, not an
  /// empty card sitting in the row.
  late final List<AppTemplate> _wheel = AppTemplate.all
      .where((t) => t.id != 'blank')
      .toList();

  late int _index = () {
    final at = _wheel.indexWhere((t) => t.id == widget.selected?.id);
    return at < 0 ? 0 : at;
  }();

  PageController? _controller;
  double? _fraction;

  /// The wheel runs on a long page list and wraps with `% _wheel.length`, so
  /// a card always has a neighbour on both sides, the way a date wheel does.
  int get _start => _wheel.length * 100 + _index;

  @override
  void initState() {
    super.initState();
    // The card in the middle is the choice, so a step that opens with nothing
    // picked takes the centred one instead of leaving a wheel with no answer.
    if (widget.selected == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.selected == null) widget.onPick(_wheel[_index]);
      });
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final width = MediaQuery.sizeOf(context).width;
    // A phone shows one card with a slice of its neighbours; a wide screen
    // leaves more of them visible so the wheel reads as a wheel.
    final fraction = width >= 1000 ? 0.34 : (width < 520 ? 0.76 : 0.5);
    if (_fraction == fraction && _controller != null) return;
    _fraction = fraction;
    final old = _controller;
    _controller = PageController(
      initialPage: _start,
      viewportFraction: fraction,
    );
    if (old != null) {
      // Disposing during a build is not allowed; the old controller is not in
      // the tree any more by the next frame.
      WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _settle(int i) {
    final at = i % _wheel.length;
    if (at == _index) return;
    setState(() => _index = at);
    widget.onPick(_wheel[at]);
  }

  /// What the wheel asks the card to draw, for a page this far from centre.
  Widget _page(int i, double offset, double artHeight) {
    final t = _wheel[i];
    final t1 = offset.clamp(-1.6, 1.6);
    final away = t1.abs();
    final shrink = 1 - away * 0.2;
    return Transform.translate(
      // The cards either side sit lower and further out: the arc, not a row.
      offset: Offset(t1 * 18, away * 26),
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0016)
          ..rotateY(t1 * 0.6)
          ..scaleByDouble(shrink, shrink, 1, 1),
        child: Opacity(
          opacity: (1 - away * 0.45).clamp(0.35, 1),
          child: TypeCard(
            template: t,
            // Only the card in the middle is the choice; the ones either side
            // offer themselves and turn to the centre when tapped.
            selected: i == _index,
            onTap: () => _goTo(i),
            artHeight: artHeight,
          ),
        ),
      ),
    );
  }

  /// Turns the wheel to a card, the way a swipe settles on it. The wheel
  /// wraps, so a step takes the shorter way round.
  void _goTo(int i) {
    final n = _wheel.length;
    final at = i % n;
    final c = _controller;
    if (c == null || !c.hasClients) {
      _settle(at);
      return;
    }
    final cur = c.page?.round() ?? _start;
    var delta = at - (cur % n);
    if (delta > n / 2) delta -= n;
    if (delta < -n / 2) delta += n;
    c.animateToPage(
      cur + delta,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  /// A round arrow under the wheel: the same move as a drag, for a mouse that
  /// does not drag or a card at the end of the wheel.
  Widget _arrow({
    required Key key,
    required IconData icon,
    required VoidCallback? onTap,
  }) => GestureDetector(
    key: key,
    onTap: onTap,
    child: Container(
      width: 34,
      height: 34,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: onTap == null ? Pui.surface2 : Pui.surface,
        shape: BoxShape.circle,
        border: Border.all(color: Pui.line),
      ),
      child: Icon(
        icon,
        size: 20,
        color: onTap == null ? Pui.muted.withValues(alpha: .35) : Pui.ink,
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final artHeight = width >= 1000 ? 240.0 : (width < 520 ? 170.0 : 190.0);
    final controller = _controller!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showHeader) ...[
          const Text(
            'ما التطبيق الذي تريد بناءه؟',
            style: TextStyle(
              color: Pui.ink,
              fontSize: 24,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'اختر القالب الذي يناسب فكرتك، وتقدر تخصصه بعدين.',
            style: TextStyle(color: Pui.muted, fontSize: 13.5),
          ),
          const SizedBox(height: 14),
        ],
        SizedBox(
          height: artHeight + 270,
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, _) {
              final page = controller.hasClients && controller.position.haveDimensions
                  ? (controller.page ?? _index.toDouble())
                  : _index.toDouble();
              return ScrollConfiguration(
                // A mouse drags the wheel like a finger does; the desktop
                // defaults drop mouse drags and the cards sat frozen.
                behavior: _WheelScrollBehavior(),
                child: PageView.builder(
                  controller: controller,
                  // Endless: `% _wheel.length` decides which card a page is.
                  itemCount: null,
                  onPageChanged: _settle,
                  padEnds: true,
                  clipBehavior: Clip.none,
                  itemBuilder: (context, i) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    // The card keeps its own height; the wheel's box only has
                    // to be tall enough to hold it.
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: _page(i % _wheel.length, i - page, artHeight),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            _arrow(
              key: const Key('template.prev'),
              icon: Icons.chevron_right,
              onTap: () => _goTo(_index - 1),
            ),
            const SizedBox(width: 6),
            Text(
              '${dashDigits('${_index + 1}')} من ${dashDigits('${_wheel.length}')}',
              key: const Key('template.counter'),
              style: const TextStyle(
                color: Pui.muted,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 6),
            _arrow(
              key: const Key('template.next'),
              icon: Icons.chevron_left,
              onTap: () => _goTo(_index + 1),
            ),
            const Spacer(),
            TextButton(
              key: const Key('template.blank'),
              onPressed: () => widget.onPick(AppTemplate.blank),
              child: const Text('ابدأ من الصفر'),
            ),
          ],
        ),
        if (widget.showHeader) ...[
          const SizedBox(height: 10),
          _summary(width),
        ],
      ],
    );
  }

  /// The bar under the wheel: what is picked, and the one way forward.
  Widget _summary(double width) {
    final picked = widget.selected;
    final line = Text(
      picked == null
          ? 'اختار قالب عشان تكمّل'
          : 'القالب المحدد: ${picked.title} — '
                '${dashDigits('${picked.components.length}')} مكونات ستُضاف تلقائيًا',
      key: const Key('template.summary'),
      style: const TextStyle(color: Pui.muted, fontSize: 12.5),
    );
    final button = GestureDetector(
      onTap: picked == null ? null : widget.onContinue,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: picked == null ? Pui.surface2 : Pui.accent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          'متابعة إلى المكونات',
          style: TextStyle(
            color: picked == null ? Pui.muted : const Color(0xFFFFFFFF),
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Pui.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Pui.line),
      ),
      child: width >= 720
          ? Row(children: [Expanded(child: line), const SizedBox(width: 12), button])
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [line, const SizedBox(height: 10), button],
            ),
    );
  }
}


class TypeCard extends StatelessWidget {
  const TypeCard({
    super.key,
    required this.template,
    required this.selected,
    required this.onTap,
    this.artHeight = 330,
  });

  final AppTemplate template;
  final bool selected;
  final VoidCallback onTap;
  final double artHeight;

  Widget _stat(IconData icon, String text) => Expanded(
    child: Column(
      children: [
        Icon(icon, size: 22, color: Pui.muted),
        const SizedBox(height: 4),
        Text(
          text,
          style: const TextStyle(
            color: Pui.ink,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final hasArt = const {'bookings', 'store', 'restaurant'}.contains(
      template.id,
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Pui.surface,
          borderRadius: BorderRadius.circular(26),
          border: Border.all(
            color: selected ? Pui.accent : Pui.line,
            width: selected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasArt)
              SizedBox(
                height: artHeight,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ClipPath(
                        clipper: const _WaveClipper(),
                        child: Image.asset(
                          'assets/templates/${template.id}.webp',
                          fit: BoxFit.cover,
                          filterQuality: FilterQuality.high,
                          isAntiAlias: true,
                          excludeFromSemantics: true,
                        ),
                      ),
                    ),
                    Positioned.fill(
                      child: IgnorePointer(
                        child: CustomPaint(painter: _WaveEdge(color: Pui.line)),
                      ),
                    ),
                    if (template.kind != template.title || template.id == 'store')
                      PositionedDirectional(
                        top: 12,
                        start: 12,
                        child: Row(
                          children: [
                            if (template.kind != template.title)
                              _ArtChip(text: template.kind),
                            if (template.kind != template.title &&
                                template.id == 'store')
                              const SizedBox(width: 6),
                            if (template.id == 'store')
                              const _ArtChip(text: 'جديد'),
                          ],
                        ),
                      ),
                    if (selected)
                      PositionedDirectional(
                        top: 12,
                        end: 12,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Pui.accent,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: Color(0xFFFFFFFF),
                          ),
                        ),
                      ),
                  ],
                ),
              )
            else
              Container(
                height: 120,
                color: Pui.surface2,
                child: Icon(templateIcon(template.id), color: Pui.ink),
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
              child: Column(
                children: [
                  Text(
                    template.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Pui.ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    template.blurb,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Pui.muted,
                      fontSize: 12.5,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      _stat(
                        Icons.settings_outlined,
                        '${dashDigits('${template.components.length}')} مكونات',
                      ),
                      Container(width: 1, height: 36, color: Pui.line),
                      _stat(
                        Icons.grid_view_rounded,
                        screensLabel(template.screens),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? Pui.accent : Pui.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Pui.accent),
                    ),
                    child: Text(
                      selected ? 'القالب المحدد' : 'اختر القالب',
                      style: TextStyle(
                        color: selected ? const Color(0xFFFFFFFF) : Pui.accent,
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Draws the same curve the art is clipped to, so the wave is visible even
/// when the picture itself fades to white at its bottom edge.
class _WaveEdge extends CustomPainter {
  const _WaveEdge({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final y = size.height - 26;
    final path = Path()
      ..moveTo(w, y)
      ..quadraticBezierTo(w * 0.75, y + 26, w * 0.5, y)
      ..quadraticBezierTo(w * 0.25, y - 26, 0, y);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(_WaveEdge old) => old.color != color;
}

/// A small label that sits on the art, the way a pricing card marks its plan.
class _ArtChip extends StatelessWidget {
  const _ArtChip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: Pui.surface,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Pui.line),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Pui.ink,
          fontSize: 11,
          fontWeight: FontWeight.w900,
          letterSpacing: .4,
        ),
      ),
    );
  }
}

/// Curves the bottom edge of a template's art the way a pricing card bends:
/// the picture keeps the top of the card and the text sits on the wave.
class _WaveClipper extends CustomClipper<Path> {
  const _WaveClipper();

  @override
  Path getClip(Size size) {
    final w = size.width;
    final y = size.height - 26;
    return Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, y)
      ..quadraticBezierTo(w * 0.75, y + 26, w * 0.5, y)
      ..quadraticBezierTo(w * 0.25, y - 26, 0, y)
      ..close();
  }

  @override
  bool shouldReclip(_WaveClipper oldClipper) => false;
}

/// The dashed «ابدأ من الصفر» card: no template, every component picked by hand.
class BlankTypeCard extends StatelessWidget {
  const BlankTypeCard({
    super.key,
    required this.selected,
    required this.onTap,
  });

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: CustomPaint(
      painter: _DashedBorder(color: selected ? Pui.accent : Pui.line),
      child: Container(
        decoration: BoxDecoration(
          color: selected ? Pui.surface2 : Pui.surface,
          borderRadius: BorderRadius.circular(26),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 56,
              height: 56,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Pui.surface2,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Pui.line),
              ),
              child: const Icon(Icons.add_rounded, size: 28, color: Pui.ink),
            ),
            const SizedBox(height: 14),
            const Text(
              'ابدأ من الصفر',
              style: TextStyle(
                color: Pui.ink,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'بدون قالب — ركّب كل المكونات بنفسك',
              textAlign: TextAlign.center,
              style: TextStyle(color: Pui.muted, fontSize: 12.5, height: 1.5),
            ),
          ],
        ),
      ),
    ),
  );
}

class _DashedBorder extends CustomPainter {
  const _DashedBorder({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const dash = 6.0;
    const gap = 4.0;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(26)),
      );
    for (final metric in path.computeMetrics()) {
      var d = 0.0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + dash), paint);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorder old) => old.color != color;
}

/// Lets a mouse drag the wheel the way a finger does. Flutter's desktop
/// defaults leave mouse drags out, so a laptop with no touchpad never moved
/// the cards.
class _WheelScrollBehavior extends MaterialScrollBehavior {
  @override
  Set<PointerDeviceKind> get dragDevices => const {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
    PointerDeviceKind.invertedStylus,
  };
}
