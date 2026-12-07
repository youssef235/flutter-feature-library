import 'package:app_core/app_core.dart';

import '../ui/pui.dart';

import 'package:material_ui/material_ui.dart';

import '../apps_store.dart';
import 'labels.dart';
import 'page_frame.dart';

class TemplatesPage extends StatefulWidget {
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
  State<TemplatesPage> createState() => _TemplatesPageState();
}

class _TemplatesPageState extends State<TemplatesPage> {
  /// Null means every template. Otherwise the template's own kind, the tab
  /// that narrows the grid.
  String? _kind;

  @override
  Widget build(BuildContext context) {
    final all = AppTemplate.all;
    final kinds = <String>[
      for (final t in all)
        if (!all.any((o) => o.kind == t.kind && all.indexOf(o) < all.indexOf(t)))
          t.kind,
    ];
    final shown = _kind == null
        ? all
        : [for (final t in all) if (t.kind == _kind) t];
    return PageFrame(
      title: 'القوالب',
      subtitle: 'اختار قالب جاهز وابدأ تطبيقك في أقل من دقيقة',
      children: [
        // Tabs, then a grid of plain tiles: an icon, a name, one line about
        // what it holds. No screenshots.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              _KindTab(
                label: 'الكل',
                active: _kind == null,
                onTap: () => setState(() => _kind = null),
              ),
              for (final k in kinds) ...[
                const SizedBox(width: 8),
                _KindTab(
                  label: k,
                  active: _kind == k,
                  onTap: () => setState(() => _kind = k),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        ResponsiveGrid(
          children: [
            for (final t in shown)
              _TemplateCard(
                template: t,
                onTap: () => widget.onPick(context, t),
              ),
          ],
        ),
      ],
    );
  }
}

class _KindTab extends StatelessWidget {
  const _KindTab({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(2),
        color: active ? Pui.accentSoft : Colors.transparent,
        border: Border.all(color: active ? Pui.accent : Pui.line),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: active ? Pui.accent : Pui.muted,
          fontSize: 12.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
  );
}

class _TemplateCard extends StatelessWidget {
  const _TemplateCard({required this.template, required this.onTap});

  final AppTemplate template;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Pui.surface,
          border: Border.all(color: Pui.line),
          borderRadius: BorderRadius.circular(2),
        ),
        // The mark sits on the same line as the name, at the start edge, so
        // the name and the icon read as one unit instead of two corners.
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      color: Pui.surface2,
                      border: Border.all(color: Pui.line),
                    ),
                    child: Icon(
                      templateIcon(template.id),
                      size: 22,
                      color: Pui.ink,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (template.kind != template.title) ...[
                          Text(
                            template.kind,
                            style: TextStyle(
                              color: Pui.muted,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: .6,
                            ),
                          ),
                          const SizedBox(height: 3),
                        ],
                        Text(
                          template.title,
                          style: TextStyle(
                            color: Pui.ink,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                template.blurb,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Pui.muted, fontSize: 12, height: 1.45),
              ),
              const SizedBox(height: 10),
              Container(height: 1, color: Pui.line),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${screensLabel(template.screens)} · '
                      '${componentsLabel(template.components.length)}',
                      style: TextStyle(
                        color: Pui.muted,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  // Forward in RTL points left; the back arrow above points
                  // right. They are not the same shape.
                  const PuiChevron(back: false, size: 14),
                ],
              ),
            ],
          ),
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
  const TemplateStep({super.key, required this.selected, required this.onPick});

  final AppTemplate? selected;
  final ValueChanged<AppTemplate> onPick;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    // One card per row on a phone: two 160px cards put the blurb on four
    // lines and make the art a stamp.
    final cols = width >= 1000 ? 4 : (width < 520 ? 1 : 2);
    final art = width >= 1000 ? 330.0 : (width < 520 ? 200.0 : 190.0);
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
                            color: Color(0xFFF6F2EA),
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
                        '${latinDigits(template.components.length)} مكونات',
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
                      selected ? 'القالب مختار' : 'اختر القالب',
                      style: TextStyle(
                        color: selected ? const Color(0xFFF6F2EA) : Pui.accent,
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
