import '../apps_store.dart';
import '../ui/dash/shell.dart' show dashDigits;
import '../ui/pui.dart';

import 'package:material_ui/material_ui.dart';

import 'labels.dart';

class TemplateStep extends StatelessWidget {
  const TemplateStep({
    super.key,
    required this.selected,
    required this.onPick,
    required this.onContinue,
  });

  final AppTemplate? selected;
  final ValueChanged<AppTemplate> onPick;

  /// «متابعة إلى المكونات»: the same step forward the header asks for.
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    // One card per row on a phone: two 160px cards put the blurb on four
    // lines and make the art a stamp.
    final cols = width >= 1000 ? 4 : (width < 520 ? 1 : 2);
    final art = width >= 1000 ? 330.0 : (width < 520 ? 200.0 : 190.0);
    final all = AppTemplate.all;
    Widget card(AppTemplate t) => t.id == 'blank'
        ? BlankTypeCard(
            selected: selected?.id == t.id,
            onTap: () => onPick(t),
          )
        : TypeCard(
            template: t,
            selected: selected?.id == t.id,
            onTap: () => onPick(t),
            artHeight: art,
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
        const SizedBox(height: 18),
        for (var i = 0; i < all.length; i += cols) ...[
          if (i > 0) const SizedBox(height: 16),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (var j = 0; j < cols; j++) ...[
                  if (j > 0) const SizedBox(width: 16),
                  Expanded(
                    child: i + j < all.length
                        ? card(all[i + j])
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          ),
        ],
        const SizedBox(height: 20),
        _summary(width),
      ],
    );
  }

  /// The bar under the grid: what is picked, and the one way forward.
  Widget _summary(double width) {
    final picked = selected;
    final line = Text(
      picked == null
          ? 'اختار قالب عشان تكمّل'
          : 'القالب المحدد: ${picked.title} — '
                '${dashDigits('${picked.components.length}')} مكونات ستُضاف تلقائيًا',
      key: const Key('template.summary'),
      style: const TextStyle(color: Pui.muted, fontSize: 12.5),
    );
    final button = GestureDetector(
      onTap: picked == null ? null : onContinue,
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: picked == null ? Pui.surface2 : Pui.accent,
          borderRadius: BorderRadius.circular(2),
          border: Border.all(color: picked == null ? Pui.line : Pui.accent),
        ),
        child: Text(
          'متابعة إلى المكونات',
          key: const Key('template.continue'),
          style: TextStyle(
            color: picked == null ? Pui.muted : const Color(0xFFFFFFFF),
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      decoration: BoxDecoration(
        color: Pui.surface,
        border: Border.all(color: Pui.line),
        borderRadius: BorderRadius.circular(2),
      ),
      child: width < 560
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [line, const SizedBox(height: 10), button],
            )
          : Row(
              children: [
                Expanded(child: line),
                const SizedBox(width: 12),
                button,
              ],
            ),
    );
  }
}

/// One app-type card in the Owner's Gemini design: phone art on top, the
/// template's real title and blurb, its real component and screen counts,
/// and a pick button. The selected card gets a blue border and glow.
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
          borderRadius: BorderRadius.circular(2),
          border: Border.all(
            color: selected ? Pui.accent : Pui.line,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasArt)
              Container(
                height: artHeight,
                padding: const EdgeInsets.only(top: 12),
                decoration: const BoxDecoration(color: Pui.surface2),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.asset(
                        'assets/templates/${template.id}.webp',
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.high,
                        isAntiAlias: true,
                        excludeFromSemantics: true,
                      ),
                    ),
                    if (template.kind != template.title)
                      PositionedDirectional(
                        top: 0,
                        start: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Pui.surface,
                            borderRadius: BorderRadius.circular(2),
                            border: Border.all(color: Pui.line),
                          ),
                          child: Text(
                            template.kind,
                            style: const TextStyle(
                              color: Pui.ink,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: .4,
                            ),
                          ),
                        ),
                      ),
                    if (template.id == 'store')
                      PositionedDirectional(
                        bottom: 8,
                        start: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Pui.surface,
                            borderRadius: BorderRadius.circular(2),
                            border: Border.all(color: Pui.line),
                          ),
                          child: const Text(
                            'جديد',
                            style: TextStyle(
                              color: Pui.ink,
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: .4,
                            ),
                          ),
                        ),
                      ),
                    if (selected)
                      PositionedDirectional(
                        top: 0,
                        end: 12,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Pui.accent,
                            borderRadius: BorderRadius.circular(2),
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
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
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
                      borderRadius: BorderRadius.circular(2),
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
          borderRadius: BorderRadius.circular(2),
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
                borderRadius: BorderRadius.circular(2),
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
        RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(2)),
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
