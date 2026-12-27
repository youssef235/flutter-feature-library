import 'package:app_core/app_core.dart';

import '../../ui/dash/shell.dart';
import '../../ui/pui.dart';

import 'package:material_ui/material_ui.dart';

import '../../apps_store.dart';
import '../../components_screen.dart';
import '../../platform_flags.dart';
import '../../component_info.dart';
import '../../ui/fade_image.dart';
import '../../ui/feature_icon_assets.dart';
import '../../component_requires.dart';
import '../labels.dart';

class ComponentPicker extends StatefulWidget {
  const ComponentPicker({
    super.key,
    required this.features,
    required this.template,
    required this.selected,
    required this.onChanged,
    this.autoAdded = const <String>{},
    this.blocked = const <String>{},
  });

  final List<FeatureModule> features;
  final AppTemplate template;
  final Set<String> selected;
  final VoidCallback onChanged;

  /// Selected because another chosen component needs them, not because the
  /// owner picked them. Their card says so instead of reading as a choice.
  final Set<String> autoAdded;

  /// Components the server refused for this template. They are not offered at
  /// all: an option that can never land is a promise the platform cannot keep.
  final Set<String> blocked;

  @override
  State<ComponentPicker> createState() => ComponentPickerState();
}

enum _PickFilter { all, chosen, notChosen }

class ComponentPickerState extends State<ComponentPicker> {
  String _query = '';
  bool _warmed = false;
  _PickFilter _filter = _PickFilter.all;
  final Set<String> _collapsed = {};

  List<FeatureModule> get _allowed => widget.features
      .where((f) => widget.template.allows(f.id))
      .where((f) => !widget.blocked.contains(f.id))
      // A feature the platform switched off is dropped before the app is
      // created, so offering it here would add a card that never lands.
      .where((f) => darkModeEnabled || f.id != 'theme_mode')
      // The same for admin: a generated app has no admin feature, so the
      // card would promise a screen the app never gets.
      .where((f) => adminFeatureEnabled || f.id != 'admin')
      .toList();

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
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_warmed) return;
    _warmed = true;
    for (final f in _allowed) {
      final path = featureIcon3dFor(f.id);
      if (path != null) precacheImage(AssetImage(path), context);
    }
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
      style: const TextStyle(color: Color(0xFF0F172A), fontSize: 14),
      decoration: InputDecoration(
        hintText: 'دوّر على مكوّن...',
        hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13.5),
        prefixIcon: const Icon(
          Icons.search,
          size: 20,
          color: Color(0xFF94A3B8),
        ),
        isDense: true,
        filled: true,
        fillColor: Colors.white,
        border: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: Color(0xFFE2E8F0)),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: Color(0xFFE2E8F0)),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
          borderSide: BorderSide(color: Color(0xFF2563EB)),
        ),
      ),
    );
    final chipsRow = Row(
      children: [
        for (final (f, label) in [
          (_PickFilter.all, 'الكل (${dashDigits('${all.length}')})'),
          (_PickFilter.chosen, 'المحدد (${dashDigits('$chosenCount')})'),
          (
            _PickFilter.notChosen,
            'غير المحدد (${dashDigits('${all.length - chosenCount}')})',
          ),
        ])
          Expanded(
            child: Padding(
              padding: const EdgeInsetsDirectional.only(end: 6),
              child: InkWell(
                key: Key('component-filter-${f.name}'),
                borderRadius: BorderRadius.circular(2),
                onTap: () => setState(() => _filter = f),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 9),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: _filter == f
                        ? const Color(0xFF2563EB)
                        : Colors.white,
                    border: Border.all(
                      color: _filter == f
                          ? const Color(0xFF2563EB)
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: _filter == f
                          ? Colors.white
                          : const Color(0xFF475569),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1200),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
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
                  'لا يوجد مكوّن بهذا الاسم.',
                  style: TextStyle(color: Pui.muted, fontSize: 13),
                ),
              ),
            LayoutBuilder(
              builder: (context, c) {
                final used = <String>{};
                final groups = <(String, IconData, List<FeatureModule>)>[];
                for (final (title, icon, ids) in componentGroups) {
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
                    for (final (gi, (title, icon, fs)) in groups.indexed) ...[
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
                        _Cards(
                          children: [
                            for (final (i, f) in fs.indexed)
                              _ComponentCard(
                                id: f.id,
                                title: ComponentsScreen.titleOf(f),
                                info: componentInfo[f.id],
                                tint: _tints[(gi + i) % _tints.length],
                                on: widget.selected.contains(f.id),
                                auto:
                                    widget.selected.contains(f.id) &&
                                    widget.autoAdded.contains(f.id),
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
        ),
      ),
    );
  }
}

/// Functional groups of the wizard's picker, in display order. A component
/// outside every group lands in the last, "أخرى", so a new feature never
/// disappears from the list.
const List<(String, IconData, List<String>)> componentGroups = [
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
      // The home strip is a display feature: it changes what the home shows.
      'banners',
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
              '${dashDigits('$chosen')} من ${dashDigits('$total')}',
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

/// One gradient card per component, in the look the Owner sent: a small
/// label, a bold title, two lines of what it does, the feature's own art and
/// a clear selected state.
class _ComponentCard extends StatelessWidget {
  const _ComponentCard({
    required this.id,
    required this.title,
    required this.info,
    required this.on,
    required this.onTap,
    required this.tint,
    this.auto = false,
    this.requiredBy,
    this.hint,
    this.onAddHint,
  });

  final String id;
  final String title;
  final ComponentInfo? info;
  final bool on;

  /// On because a chosen component needs it, not because the owner picked it.
  final bool auto;
  final VoidCallback onTap;

  /// The pastel block the icon sits on: one of the platform's five.
  final Color tint;

  /// Title of a chosen component that needs this one, when there is one.
  final String? requiredBy;

  /// A one-line offer to add the components this one partners with.
  final String? hint;
  final VoidCallback? onAddHint;

  @override
  Widget build(BuildContext context) {
    final screens = info?.adds.length ?? 0;
    final iconPath = featureIcon3dFor(id);
    final fallback = AppIcon(
      id,
      size: 44,
      color: Pui.muted,
      fallbackIcon: info?.icon ?? Icons.extension_rounded,
    );
    final mark = iconPath == null
        ? fallback
        : FadeImage(
            iconPath,
            width: 68,
            height: 68,
            errorBuilder: (_) => fallback,
          );
    final meta = [
      'بيضيف: ${screensLabel(screens)}',
      if (requiredBy != null) 'مطلوب لـ $requiredBy',
    ].join(' · ');
    final hintText = hint == null
        ? null
        : GestureDetector(
            key: const Key('component-add-partners'),
            onTap: onAddHint,
            child: Text(
              '$hint · ضيفه',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF2563EB),
                fontSize: 11,
                fontWeight: FontWeight.w800,
                decoration: TextDecoration.underline,
              ),
            ),
          );
    final button = Container(
      height: 34,
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: auto
            ? const Color(0xFFFEF6E0)
            : on
            ? const Color(0xFFE2E8F0)
            : const Color(0xFF2563EB),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            auto ? 'لازمة ✓' : (on ? 'مضاف ✓' : 'إضافة'),
            style: TextStyle(
              color: on ? const Color(0xFF0F172A) : Colors.white,
              fontSize: 12.5,
              fontWeight: FontWeight.w800,
              height: 1,
            ),
          ),
        ],
      ),
    );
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
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: on
                ? Border.all(color: const Color(0xFF2563EB), width: 2)
                : null,
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: .08),
                blurRadius: 20,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                height: 110,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: tint,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(19),
                          ),
                        ),
                      ),
                    ),
                    Center(child: mark),
                    if (on)
                      PositionedDirectional(
                        top: 8,
                        start: 8,
                        child: Container(
                          width: 20,
                          height: 20,
                          alignment: Alignment.center,
                          decoration: const BoxDecoration(
                            color: Color(0xFF2563EB),
                            shape: BoxShape.circle,
                          ),
                          child: const DashTick(color: Colors.white, size: 11),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 100,
                        // A fixed box keeps every card's button on one line;
                        // the clip stops a long name from painting outside it.
                        child: ClipRect(
                          child: OverflowBox(
                            alignment: AlignmentDirectional.topStart,
                            maxHeight: double.infinity,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF0F172A),
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                    height: 1.25,
                                  ),
                                ),
                                if (info != null) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    info!.what,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Color(0xFF64748B),
                                      fontSize: 12.5,
                                      height: 1.35,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 5),
                                Text(
                                  meta,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Color(0xFF94A3B8),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (hintText != null) ...[
                        const SizedBox(height: 5),
                        hintText,
                      ],
                      const Spacer(),
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: button,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The five pastel blocks the cards' icons sit on, in the platform's palette.
const List<Color> _tints = <Color>[
  Color(0xFFE8F0FE),
  Color(0xFFE6F6EC),
  Color(0xFFFDEDE3),
  Color(0xFFF0EAFB),
  Color(0xFFFEF6E0),
];

/// The feature cards: three across on a desktop, two on a tablet, one on a
/// phone, 16 apart, and every card in a row as tall as the tallest one.
class _Cards extends StatelessWidget {
  const _Cards({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) {
      final cols = c.maxWidth >= 640
          ? 3
          : c.maxWidth >= 460
          ? 2
          : 1;
      return Column(
        children: [
          for (var i = 0; i < children.length; i += cols) ...[
            if (i > 0) const SizedBox(height: 16),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var j = 0; j < cols; j++) ...[
                    if (j > 0) const SizedBox(width: 16),
                    Expanded(
                      child: i + j < children.length
                          ? children[i + j]
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      );
    },
  );
}
