import 'package:app_core/app_core.dart';

import '../../ui/pui.dart';

import 'package:material_ui/material_ui.dart';

import '../../apps_store.dart';
import '../../components_screen.dart';
import '../../component_info.dart';
import '../../component_requires.dart';
import '../labels.dart';
import '../page_frame.dart';


class ComponentPicker extends StatefulWidget {
  const ComponentPicker({
    super.key,
    required this.features,
    required this.template,
    required this.selected,
    required this.onChanged,
  });

  final List<FeatureModule> features;
  final AppTemplate template;
  final Set<String> selected;
  final VoidCallback onChanged;

  @override
  State<ComponentPicker> createState() => ComponentPickerState();
}

enum _PickFilter { all, chosen, notChosen }

class ComponentPickerState extends State<ComponentPicker> {
  String _query = '';
  _PickFilter _filter = _PickFilter.all;
  final Set<String> _collapsed = {};

  List<FeatureModule> get _allowed =>
      widget.features.where((f) => widget.template.allows(f.id)).toList();

  /// Recommended partners of [id] that this template offers and the user
  /// has not chosen yet. These are suggestions, never hard requirements:
  /// features stay independent and talk through host-wired events.
  List<FeatureModule> _missingPartners(String id) {
    final partners = componentPartners[id] ?? const <String>[];
    return [
      for (final f in _allowed)
        if (partners.contains(f.id) && !widget.selected.contains(f.id)) f,
    ];
  }

  /// Title of the first chosen component that needs [id], if any.
  String? _requiredBy(String id) {
    for (final f in widget.features) {
      if (f.id != id &&
          widget.selected.contains(f.id) &&
          (componentRequires[f.id] ?? const <String>[]).contains(id)) {
        return ComponentsScreen.titleOf(f);
      }
    }
    return null;
  }

  void _toggle(String id) {
    setState(() {
      if (!widget.selected.remove(id)) widget.selected.add(id);
    });
    widget.onChanged();
  }

  @override
  Widget build(BuildContext context) {
    final all = _allowed;
    final q = _query.trim();
    final list = all.where((f) {
      final on = widget.selected.contains(f.id);
      if (_filter == _PickFilter.chosen && !on) return false;
      if (_filter == _PickFilter.notChosen && on) return false;
      if (q.isEmpty) return true;
      final info = componentInfo[f.id];
      final hay =
          '${ComponentsScreen.titleOf(f)} ${info?.what ?? ''} '
          '${info?.adds.join(' ') ?? ''}';
      return hay.contains(q);
    }).toList();
    final chosenCount = all.where((f) => widget.selected.contains(f.id)).length;
    final searchField = TextField(
      key: const Key('component-search'),
      onChanged: (v) => setState(() => _query = v),
      style: TextStyle(color: Pui.ink, fontSize: 14),
      decoration: InputDecoration(
        hintText: 'دوّر على مكوّن...',
        hintStyle: TextStyle(color: Pui.muted, fontSize: 13.5),
        prefixIcon: Icon(Icons.search, size: 20, color: Pui.muted),
        isDense: true,
        filled: true,
        fillColor: Pui.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: Pui.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: BorderSide(color: Pui.line),
        ),
      ),
    );
    final chipsRow = Row(
      children: [
        for (final (f, label) in [
          (_PickFilter.all, 'الكل (${arabicDigits(all.length)})'),
          (_PickFilter.chosen, 'المحدد (${arabicDigits(chosenCount)})'),
          (
            _PickFilter.notChosen,
            'غير المحدد (${arabicDigits(all.length - chosenCount)})',
          ),
        ])
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: InkWell(
                key: Key('component-filter-${f.name}'),
                borderRadius: BorderRadius.circular(10),
                onTap: () => setState(() => _filter = f),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: _filter == f ? Pui.primary : Pui.surface,
                    border: Border.all(
                      color: _filter == f ? Pui.primary : Pui.soft,
                      width: 2,
                    ),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _filter == f ? Colors.white : Pui.muted,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Pui.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Pui.line),
          ),
          child: LayoutBuilder(
            builder: (context, c) => c.maxWidth >= 640
                ? Row(
                    children: [
                      SizedBox(width: 330, child: chipsRow),
                      const SizedBox(width: 12),
                      Expanded(child: searchField),
                    ],
                  )
                : Column(
                    children: [
                      searchField,
                      const SizedBox(height: 10),
                      chipsRow,
                    ],
                  ),
          ),
        ),
        const SizedBox(height: 12),
        if (list.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'مفيش مكوّن بالاسم ده.',
              style: TextStyle(color: Pui.muted, fontSize: 13),
            ),
          ),
        LayoutBuilder(
          builder: (context, c) {
            final used = <String>{};
            final groups = <(String, IconData, List<FeatureModule>)>[];
            for (final (title, icon, ids) in _componentGroups) {
              final fs = [
                for (final f in list)
                  if (ids.contains(f.id)) f,
              ];
              used.addAll(ids);
              if (fs.isNotEmpty) groups.add((title, icon, fs));
            }
            final rest = [
              for (final f in list)
                if (!used.contains(f.id)) f,
            ];
            if (rest.isNotEmpty) {
              groups.add(('أخرى', Icons.extension_rounded, rest));
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final (title, icon, fs) in groups) ...[
                  _GroupHeader(
                    title,
                    icon,
                    fs.where((f) => widget.selected.contains(f.id)).length,
                    fs.length,
                    open: !_collapsed.contains(title),
                    onTap: () => setState(() {
                      if (!_collapsed.remove(title)) _collapsed.add(title);
                    }),
                  ),
                  if (!_collapsed.contains(title))
                    ResponsiveGrid(
                      compact: true,
                      children: [
                        for (final f in fs)
                          _ComponentCard(
                            id: f.id,
                            title: ComponentsScreen.titleOf(f),
                            info: componentInfo[f.id],
                            on: widget.selected.contains(f.id),
                            onTap: () => _toggle(f.id),
                            requiredBy: _requiredBy(f.id),
                            hint:
                                widget.selected.contains(f.id) &&
                                    _missingPartners(f.id).isNotEmpty
                                ? 'يشتغل أحسن مع: ${_missingPartners(f.id).map(ComponentsScreen.titleOf).join('، ')}'
                                : null,
                            onAddHint: () {
                              for (final p in _missingPartners(f.id)) {
                                widget.selected.add(p.id);
                              }
                              setState(() {});
                              widget.onChanged();
                            },
                          ),
                      ],
                    ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

/// Functional groups of the wizard's picker, in display order. A component
/// outside every group lands in the last, "أخرى", so a new feature never
/// disappears from the list.
const List<(String, IconData, List<String>)> _componentGroups = [
  (
    'الحسابات والأساسيات',
    Icons.person_rounded,
    ['auth', 'profile', 'settings', 'notifications', 'theme_mode', 'addresses'],
  ),
  (
    'العرض والبحث',
    Icons.storefront_rounded,
    [
      'catalog',
      'store_catalog',
      'booking_catalog',
      'booking_search',
      'booking_branches',
    ],
  ),
  (
    'الطلب والدفع',
    Icons.shopping_bag_rounded,
    [
      'cart',
      'store_cart',
      'store_payment',
      'orders',
      'store_orders',
      'coupons',
      'store_coupons',
      'loyalty',
    ],
  ),
  (
    'الحجز',
    Icons.event_available_rounded,
    ['booking_flow', 'my_bookings', 'booking_reminders'],
  ),
  (
    'التفاعل والدعم',
    Icons.forum_rounded,
    [
      'favorites',
      'store_favorites',
      'rating',
      'booking_rating',
      'support',
      'store_support',
      'booking_chat',
    ],
  ),
];

class _GroupHeader extends StatelessWidget {
  const _GroupHeader(
    this.title,
    this.icon,
    this.chosen,
    this.total, {
    this.open = true,
    this.onTap,
  });
  final String title;
  final IconData icon;
  final int chosen;
  final int total;
  final bool open;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.only(top: 14, bottom: 10),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: Pui.ink,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Text(
              '${arabicDigits(chosen)} من ${arabicDigits(total)}',
              style: TextStyle(color: Pui.muted, fontSize: 12),
            ),
            const SizedBox(width: 6),
            Icon(
              open
                  ? Icons.keyboard_arrow_up_rounded
                  : Icons.keyboard_arrow_down_rounded,
              size: 22,
              color: Pui.muted,
            ),
          ],
        ),
      ),
    );
  }
}

class _ComponentCard extends StatelessWidget {
  const _ComponentCard({
    required this.id,
    required this.title,
    required this.info,
    required this.on,
    required this.onTap,
    this.requiredBy,
    this.hint,
    this.onAddHint,
  });

  final String id;
  final String title;
  final ComponentInfo? info;
  final bool on;
  final VoidCallback onTap;

  /// Title of a chosen component that needs this one, when there is one.
  final String? requiredBy;
  final String? hint;
  final VoidCallback? onAddHint;

  @override
  Widget build(BuildContext context) {
    final screens = info?.adds.length ?? 0;
    return Semantics(
      button: true,
      selected: on,
      label: title,
      child: GestureDetector(
        key: Key('component-card-$id'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
          decoration: BoxDecoration(
            color: on ? Pui.accentSoft : Pui.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: on ? Pui.primary : Pui.line,
              width: on ? 1.8 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Align(
                alignment: AlignmentDirectional.topEnd,
                child: Icon(
                  on
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: on ? Pui.primary : Pui.line,
                  size: 22,
                ),
              ),
              Icon(
                info?.icon ?? Icons.extension_rounded,
                color: Pui.primary,
                size: 30,
              ),
              const SizedBox(height: 8),
              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Pui.ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (info != null) ...[
                const SizedBox(height: 4),
                Text(
                  info!.what,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Pui.muted,
                    fontSize: 11.5,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
                Tooltip(
                  message: info!.adds.join(' • '),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.desktop_windows_outlined,
                        size: 13,
                        color: Pui.muted,
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Text(
                          'بيضيف: ${arabicDigits(screens)} ${screens == 1 ? 'شاشة' : 'شاشات'}',
                          style: TextStyle(color: Pui.muted, fontSize: 11),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              if (requiredBy != null) ...[
                const SizedBox(height: 8),
                PuiTag(
                  on
                      ? 'مطلوب لـ $requiredBy'
                      : 'هيتضاف تلقائيًا · مطلوب لـ $requiredBy',
                  tone: PuiTone.warn,
                ),
              ],
              if (hint != null) ...[
                const SizedBox(height: 8),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 8,
                  children: [
                    Text(
                      hint!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Pui.ink,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    GestureDetector(
                      key: const Key('component-add-partners'),
                      onTap: onAddHint,
                      child: Text(
                        'ضيفه',
                        style: TextStyle(
                          color: Pui.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
