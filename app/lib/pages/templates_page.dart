import '../apps_store.dart';
import '../ui/dash/shell.dart' show dashDigits;
import '../ui/pui.dart';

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
    final fraction = width >= 1000 ? 0.46 : (width < 520 ? 0.82 : 0.66);
    if (_fraction == fraction && _controller != null) return;
    _fraction = fraction;
    final old = _controller;
    _controller = PageController(initialPage: _index, viewportFraction: fraction);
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
    if (i == _index) return;
    setState(() => _index = i);
    widget.onPick(_wheel[i]);
  }

  /// What the wheel asks the card to draw, for a page this far from centre.
  Widget _page(AppTemplate t, double offset, double artHeight) {
    final t1 = offset.clamp(-1.6, 1.6);
    final away = t1.abs();
    final shrink = 1 - away * 0.14;
    return Transform.translate(
      // The cards either side sit a little lower: the arc, not a flat row.
      offset: Offset(0, away * 30),
      child: Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()
          ..setEntry(3, 2, 0.0014)
          ..rotateY(t1 * 0.42)
          ..scaleByDouble(shrink, shrink, 1, 1),
        child: Opacity(
          opacity: (1 - away * 0.42).clamp(0.4, 1),
          child: TypeCard(
            template: t,
            selected: widget.selected?.id == t.id,
            onTap: () => widget.onPick(t),
            artHeight: artHeight,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final artHeight = width >= 1000 ? 300.0 : (width < 520 ? 180.0 : 210.0);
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
          height: artHeight + 300,
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, _) {
              final page = controller.hasClients && controller.position.haveDimensions
                  ? (controller.page ?? _index.toDouble())
                  : _index.toDouble();
              return PageView.builder(
                controller: controller,
                itemCount: _wheel.length,
                onPageChanged: _settle,
                padEnds: true,
                itemBuilder: (context, i) => Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  // The card keeps its own height; the wheel's box only has to
                  // be tall enough to hold it.
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: _page(_wheel[i], i - page, artHeight),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Text(
              '${dashDigits('${_index + 1}')} من ${dashDigits('${_wheel.length}')}',
              key: const Key('template.counter'),
              style: const TextStyle(
                color: Pui.muted,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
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
