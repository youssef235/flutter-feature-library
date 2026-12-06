import 'package:app_core/app_core.dart';

import '../ui/pui.dart';

import 'package:material_ui/material_ui.dart';

import '../apps_store.dart';
import 'labels.dart';
import 'page_frame.dart';

class TemplatesPage extends StatelessWidget {
  const TemplatesPage({
    super.key,
    required this.features,
    required this.store,
    required this.onPick,
  });

  final List<FeatureModule> features;
  final AppsStore store;

  /// Opens the wizard on the template the visitor picked. The host app owns
  /// that navigation, so this page never imports the wizard itself.
  final void Function(BuildContext context, AppTemplate template) onPick;

  @override
  Widget build(BuildContext context) {
    return PageFrame(
      title: 'القوالب',
      subtitle: 'اختار قالب جاهز وابدأ تطبيقك في أقل من دقيقة',
      children: [
        ResponsiveGrid(
          children: [
            for (final t in AppTemplate.all)
              _TemplateCard(
                template: t,
                onTap: () => onPick(context, t),
              ),
          ],
        ),
      ],
    );
  }
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({required this.template, required this.onTap});

  final AppTemplate template;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = Color(template.colorValue);
    final white = Colors.white;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [color, Color.lerp(color, Colors.white, .34)!],
          ),
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: .3),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 164,
              child: Image.asset(
                'assets/templates/${template.id}.webp',
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                filterQuality: FilterQuality.high,
                excludeFromSemantics: true,
                errorBuilder: (_, _, _) => ColoredBox(
                  color: white.withValues(alpha: .18),
                  child: Icon(templateIcon(template.id), color: white),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (template.kind != template.title) ...[
                    Text(
                      template.kind,
                      style: TextStyle(
                        color: white.withValues(alpha: .95),
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: .6,
                      ),
                    ),
                    const SizedBox(height: 3),
                  ],
                  Text(
                    template.title,
                    style: TextStyle(
                      color: white,
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    template.blurb,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: white.withValues(alpha: .93),
                      fontSize: 12,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${arabicDigits(template.screens)} شاشة · '
                          '${arabicDigits(template.components.length)} مكوّنات',
                          style: TextStyle(
                            color: white.withValues(alpha: .95),
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.chevron_left,
                        size: 20,
                        color: white.withValues(alpha: .9),
                      ),
                    ],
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

/// Step 1 of the wizard (app type), laid out per the owner's approved
/// mockup: a white card on one side carrying "اختر نوع تطبيقك" and a 2x2
/// grid of the four real templates, and a live phone preview of the selected
/// template on the other. The preview is the real embedded preview of the
/// whole template; before any pick it shows a neutral note instead of
/// pretending a choice, and the custom (blank) template explains why it has
/// no canned preview. On a narrow page the cards stack and the preview stays
/// out, like before.
class TemplateStep extends StatelessWidget {
  const TemplateStep({
    super.key,
    required this.selected,
    required this.onPick,
  });

  final AppTemplate? selected;
  final ValueChanged<AppTemplate> onPick;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final cols = width >= 1000 ? 4 : 2;
    final art = width >= 1000 ? 330.0 : 190.0;
    final all = AppTemplate.all;
    Widget card(AppTemplate t) => TypeCard(
      template: t,
      selected: selected?.id == t.id,
      onTap: () => onPick(t),
      artHeight: art,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'اختر نوع التطبيق',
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
      ],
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
    final hasArt = const {
      'blank',
      'bookings',
      'store',
      'restaurant',
    }.contains(template.id);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Pui.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: selected ? Pui.primary : Pui.line,
            width: selected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: (selected ? Pui.primary : const Color(0xFF1E3A8A))
                  .withValues(alpha: selected ? 0.22 : 0.07),
              blurRadius: selected ? 26 : 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hasArt)
              Container(
                height: artHeight,
                padding: const EdgeInsets.only(top: 12),
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: const Alignment(0, 0.3),
                    radius: 0.9,
                    colors: [
                      Color(template.colorValue).withValues(alpha: 0.18),
                      Color(template.colorValue).withValues(alpha: 0.0),
                    ],
                  ),
                ),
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
                          color: Color(template.colorValue),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          template.kind,
                          style: const TextStyle(
                            color: Colors.white,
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
                            color: Color(template.colorValue),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.check_rounded,
                            size: 16,
                            color: Colors.white,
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
                        '${arabicDigits(template.components.length)} مكونات',
                      ),
                      Container(width: 1, height: 36, color: Pui.line),
                      _stat(
                        Icons.grid_view_rounded,
                        '${arabicDigits(template.screens)} شاشات',
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Container(
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? Pui.primary : Pui.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Pui.primary, width: 1.5),
                    ),
                    child: Text(
                      selected ? 'القالب مختار' : 'اختر القالب',
                      style: TextStyle(
                        color: selected ? Colors.white : Pui.primary,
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
