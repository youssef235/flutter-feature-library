import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../app_pages.dart';
import '../../apps_store.dart';
import '../../component_info.dart';
import '../../component_requires.dart';
import '../../pages/account_page.dart';
import '../../pages/wizard/component_picker.dart';
import '../../pages/wizard/new_app_wizard.dart';
import '../../platform_flags.dart';
import 'shell.dart';

/// الفيتشرز, the dashboard's third screen: the catalog of the chosen template
/// with its own groups, its real requirement rules, and the search. Every
/// count here is computed from the features and the dependency data, never
/// written by hand.
class DashFeaturesPage extends StatefulWidget {
  const DashFeaturesPage({
    super.key,
    required this.features,
    required this.store,
    required this.template,
    this.initialComponents,
  });

  final List<FeatureModule> features;
  final AppsStore store;
  final AppTemplate template;

  /// Features to start with, when the pick came from an existing app.
  final List<String>? initialComponents;

  @override
  State<DashFeaturesPage> createState() => _DashFeaturesPageState();
}

class _DashFeaturesPageState extends State<DashFeaturesPage> {
  late final Set<String> _picked = {
    ...(widget.initialComponents ?? widget.template.components),
  };
  final _search = TextEditingController();
  String _group = 'الكل';

  /// Every feature the catalog knows, in the catalog's own group order: the
  /// screen reads the catalog, never the composed registry of one build.
  static final List<String> _catalog = () {
    final ids = <String>[];
    for (final (_, _, group) in componentGroups) {
      for (final id in group) {
        if (!ids.contains(id)) ids.add(id);
      }
    }
    for (final id in componentInfo.keys) {
      if (!ids.contains(id)) ids.add(id);
    }
    // Dark mode is hidden, not deleted: see platform_flags.dart.
    if (!darkModeEnabled) ids.remove('theme_mode');
    return ids;
  }();

  List<String> get _allowed =>
      _catalog.where((id) => widget.template.allows(id)).toList();

  String _name(String id) =>
      componentInfo[id]?.adds.firstOrNull ?? componentInfo[id]?.what ?? id;

  /// A feature whose own `requires` are not all picked yet.
  bool _locked(String id) =>
      (componentRequires[id] ?? const []).any((r) => !_picked.contains(r));

  /// A picked feature that another picked feature needs: it cannot be dropped.
  bool _required(String id) => _allowed.any(
    (g) =>
        g != id &&
        _picked.contains(g) &&
        (componentRequires[g] ?? const []).contains(id),
  );

  String? _needs(String id) {
    final missing = [
      for (final r in componentRequires[id] ?? const <String>[])
        if (!_picked.contains(r)) r,
    ];
    if (missing.isEmpty) return null;
    return missing.map(_name).join('، ');
  }

  /// The features the owner ticked by hand, as opposed to the ones a
  /// requirement pulled in with them.
  final Set<String> _manual = {};

  void _toggle(String id) {
    if (_locked(id) || _required(id)) return;
    setState(() {
      if (_picked.remove(id)) {
        _manual.remove(id);
      } else {
        _manual.add(id);
        _picked.add(id);
        // The platform adds a feature's requirements with it, so the screen
        // shows the same set the app will actually get.
        _picked.addAll(componentRequires[id] ?? const []);
      }
    });
  }

  void _next() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => NewAppWizard(
          features: widget.features,
          store: widget.store,
          initial: widget.template,
          initialComponents: _picked.toList(),
          initialStep: 2,
        ),
      ),
    );
  }

  void _account() => Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) =>
          AccountPage(store: widget.store, features: widget.features),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = Dash.of(context);
    final auth = widget.features.whereType<AuthFeature>().firstOrNull;
    return BlocBuilder<AuthCubit, AuthState>(
      bloc: auth?.cubit,
      builder: (context, state) {
        final session = state is AuthSignedIn ? state.session : null;
        final name = (session?.displayName.isNotEmpty ?? false)
            ? session!.displayName
            : (session?.email ?? '');
        widget.store.bindUser(session?.userId);
        return ListenableBuilder(
          listenable: widget.store,
          builder: (context, _) => DashShell(
            name: name,
            crumbs: const ['تطبيقاتي', 'تطبيق جديد', 'الفيتشرز'],
            active: 'apps',
            store: widget.store,
            onHome: () =>
                Navigator.of(context)
                    .pushNamedAndRemoveUntil('/home', (_) => false),
            onApps: () => Navigator.of(context).popUntil((r) => r.isFirst),
            onAccount: _account,
            header: _StickyBar(
              t,
              picked: _picked.length,
              onBack: () => Navigator.of(context).maybePop(),
              onNext: _next,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Head(t, template: widget.template),
                const SizedBox(height: 16),
                const _Banner(),
                const SizedBox(height: 16),
                _Filters(
                  t,
                  group: _group,
                  onGroup: (g) => setState(() => _group = g),
                  search: _search,
                  onSearch: () => setState(() {}),
                  counts: _counts(),
                ),
                const SizedBox(height: 10),
                _Count(
                  t,
                  picked: _picked.where(_allowed.contains).length,
                  total: _allowed.length,
                  mine: _manual.where(_allowed.contains).length,
                ),
                const SizedBox(height: 6),
                _Grid(
                  t,
                  ids: _visible(),
                  nameOf: _name,
                  groupOf: _groupOf,
                  picked: _picked,
                  locked: _locked,
                  required: _required,
                  needs: _needs,
                  onOpen: _openSheet,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Opens the detail sheet on one card. The arrows walk the same list the
  /// grid is showing, so a filter narrows what the sheet walks too.
  void _openSheet(String id) {
    final ids = [for (final (_, items) in _rows()) ...items];
    if (ids.isEmpty) return;
    var index = ids.indexOf(id);
    if (index < 0) index = 0;
    final t = Dash.of(context);
    showDialog<void>(
      context: context,
      barrierColor: t.ink.withValues(alpha: .38),
      builder: (_) => StatefulBuilder(
        builder: (context, setSheet) => _Sheet(
          t,
          ids: ids,
          index: index,
          nameOf: _name,
          groupOf: _groupOf,
          picked: (i) => _picked.contains(i),
          locked: _locked,
          required: _required,
          needs: _needs,
          onToggle: (i) {
            _toggle(i);
            setSheet(() {});
          },
          onMove: (i) => setSheet(() => index = i),
        ),
      ),
    );
  }

  Map<String, int> _counts() {
    final allowed = _allowed;
    return {
      'الكل': allowed.length,
      for (final (title, _, ids) in componentGroups)
        title: allowed.where(ids.contains).length,
    };
  }

  /// The flat list the grid draws, in the catalog's own group order.
  List<String> _visible() => [for (final (_, items) in _rows()) ...items];

  /// The feature's own group, shown as the small badge on its card.
  String _groupOf(String id) {
    for (final (title, _, ids) in componentGroups) {
      if (ids.contains(id)) return title;
    }
    return 'أخرى';
  }

  /// The rows to draw: filtered by the chip and the search, grouped, with a
  /// feature outside every group landing in «أخرى» instead of disappearing.
  List<(String, List<String>)> _rows() {
    final q = _search.text.trim();
    final allowed = _allowed.where((id) {
      if (q.isNotEmpty && !_name(id).contains(q)) return false;
      if (_group != 'الكل') {
        final ids = componentGroups
            .where((g) => g.$1 == _group)
            .expand((g) => g.$3)
            .toList();
        if (!ids.contains(id)) return false;
      }
      return true;
    }).toList();
    final out = <(String, List<String>)>[];
    final seen = <String>{};
    for (final (title, _, ids) in componentGroups) {
      final inGroup = allowed.where(ids.contains).toList();
      if (inGroup.isEmpty) continue;
      seen.addAll(inGroup);
      out.add((title, inGroup));
    }
    final rest = allowed.where((id) => !seen.contains(id)).toList();
    if (rest.isNotEmpty) out.add(('أخرى', rest));
    return out;
  }
}

class _Head extends StatelessWidget {
  const _Head(this.t, {required this.template});

  final Dash t;
  final AppTemplate template;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('الفيتشرز', style: t.a(26)),
      const SizedBox(height: 6),
      Text(
        'قالب «${template.title}». اختار اللي تطبيقك يحتاجه، وكل فيتشر بيعتمد على '
        'تاني بيتضاف معاه.',
        style: t.p(12, FontWeight.w400, t.muted),
      ),
    ],
  );
}

/// The catalog's banner: the owner's art, cropped from its start side so the
/// phone in it stays in frame at any width, and capped in height so it never
/// pushes the features below the fold.
class _Banner extends StatelessWidget {
  const _Banner();

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      // The band takes the art's own 3:1 shape: the width decides the height,
      // so the drawing is never cropped and never letterboxed.
      final width = box.maxWidth.isFinite
          ? box.maxWidth
          : MediaQuery.sizeOf(context).width;
      return SizedBox(
        width: double.infinity,
        height: width / (1600 / 533),
        child: Image.asset(
          'assets/banner/features-banner.jpg',
          fit: BoxFit.cover,
          alignment: AlignmentDirectional.centerStart,
          filterQuality: FilterQuality.medium,
        ),
      );
    },
  );
}

/// The step bar and the two actions, pinned under the top bar so «التالي»
/// stays in reach while the list scrolls.
class _StickyBar extends StatelessWidget {
  const _StickyBar(
    this.t, {
    required this.picked,
    required this.onBack,
    required this.onNext,
  });

  final Dash t;
  final int picked;
  final VoidCallback onBack;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    // The five steps plus two buttons do not fit one phone row, so the steps
    // get their own line and scroll sideways instead of squeezing.
    final narrow = MediaQuery.sizeOf(context).width < 700;
    final back = DashGhostButton(t, label: 'رجوع', onTap: onBack);
    final next = DashPrimaryButton(
      t,
      label: 'التالي — الهوية',
      onTap: onNext,
      enabled: picked > 0,
    );
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: narrow ? 16 : 40,
        vertical: narrow ? 10 : 0,
      ),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: t.line)),
      ),
      child: narrow
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DashStepBar(t, current: 1),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    back,
                    const SizedBox(width: 12),
                    Expanded(child: next),
                  ],
                ),
              ],
            )
          : SizedBox(
              height: 64,
              child: Row(
                children: [
                  DashStepBar(t, current: 1),
                  const Spacer(),
                  back,
                  const SizedBox(width: 12),
                  next,
                ],
              ),
            ),
    );
  }
}

class _Filters extends StatelessWidget {
  const _Filters(
    this.t, {
    required this.group,
    required this.onGroup,
    required this.search,
    required this.onSearch,
    required this.counts,
  });

  final Dash t;
  final String group;
  final ValueChanged<String> onGroup;
  final TextEditingController search;
  final VoidCallback onSearch;
  final Map<String, int> counts;

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 700;
    final chips = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final e in counts.entries)
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 6),
            child: DashChip(
              t,
              label: e.key,
              count: e.value,
              active: group == e.key,
              onTap: () => onGroup(e.key),
            ),
          ),
      ],
    );
    final label = Text('الفلاتر', style: t.p(11, FontWeight.w400, t.muted));
    final field = Container(
      height: 38,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(border: Border.all(color: t.line)),
      child: Row(
        children: [
          BannaIcon('catalog', size: 14, color: t.muted),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: search,
              onChanged: (_) => onSearch(),
              style: t.p(12).copyWith(height: 1.2),
              cursorColor: t.ink,
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                hintText: 'دوّر على فيتشر',
                hintStyle: t.p(12, FontWeight.w400, t.muted),
              ),
            ),
          ),
        ],
      ),
    );
    // The reference's search button. It applies the query that is already
    // filtering as you type, and drops the keyboard.
    final button = Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          FocusScope.of(context).unfocus();
          onSearch();
        },
        child: Container(
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 18),
          alignment: Alignment.center,
          color: t.accent,
          child: Text('بحث', style: t.p(12, FontWeight.w600, t.panel)),
        ),
      ),
    );
    if (narrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [label, const SizedBox(width: 10), chips]),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: field),
              const SizedBox(width: 8),
              button,
            ],
          ),
        ],
      );
    }
    return Row(
      children: [
        label,
        const SizedBox(width: 12),
        Flexible(
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: chips,
          ),
        ),
        const SizedBox(width: 16),
        SizedBox(width: 210, child: field),
        const SizedBox(width: 8),
        button,
      ],
    );
  }
}

/// How many of the template's features are on, out of how many it allows.
/// It counts the same set the cards draw, so it can never disagree with the
/// cards under it.
class _Count extends StatelessWidget {
  const _Count(
    this.t, {
    required this.picked,
    required this.total,
    this.mine = 0,
  });

  final Dash t;
  final int picked;
  final int total;

  /// The ones the owner ticked by hand; the rest came with the template or
  /// with another feature, and the line says so.
  final int mine;

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: Text(
      mine > 0 && mine < picked
          ? '${dashDigits('$picked')} من ${dashDigits('$total')} في التطبيق · '
                '${dashDigits('$mine')} اختارتهم بنفسك'
          : '${dashDigits('$picked')} من ${dashDigits('$total')} في التطبيق',
      style: t.p(11, FontWeight.w400, t.muted),
    ),
  );
}

/// One continuous grid, the way the reference does it: no group headers and
/// no counters between the cards. The groups live in the filter row only.
class _Grid extends StatelessWidget {
  const _Grid(
    this.t, {
    required this.ids,
    required this.nameOf,
    required this.groupOf,
    required this.picked,
    required this.locked,
    required this.required,
    required this.needs,
    required this.onOpen,
  });

  final Dash t;
  final List<String> ids;
  final String Function(String) nameOf;
  final String Function(String) groupOf;
  final Set<String> picked;
  final bool Function(String) locked;
  final bool Function(String) required;
  final String? Function(String) needs;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    if (ids.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
          children: [
            Text('مفيش فيتشر بالاسم ده', style: t.a(17)),
            const SizedBox(height: 8),
            Text(
              'جرّب اسم تاني، أو شيل الفلتر وشوف الكل.',
              style: t.p(12, FontWeight.w400, t.muted),
            ),
          ],
        ),
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        final columns = box.maxWidth >= 1100
            ? 3
            : (box.maxWidth >= 700 ? 2 : 1);
        const gap = 14.0;
        final cardWidth = (box.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final id in ids)
              SizedBox(
                width: cardWidth,
                height: 156,
                child: _Card(
                  t,
                  id: id,
                  name: nameOf(id),
                  group: groupOf(id),
                  picked: picked.contains(id),
                  locked: locked(id),
                  required: required(id),
                  onTap: () => onOpen(id),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// One feature, built on the reference card: the name with a small badge on
/// the same line, a grey description, and at the bottom a tinted icon square
/// at the start with «عرض المزيد ←» at the end. No rule, no footer row.
class _Card extends StatelessWidget {
  const _Card(
    this.t, {
    required this.id,
    required this.name,
    required this.group,
    required this.picked,
    required this.locked,
    required this.required,
    required this.onTap,
  });

  final Dash t;
  final String id;
  final String name;
  final String group;
  final bool picked;
  final bool locked;
  final bool required;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dim = locked && !picked;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: t.panel,
                border: Border.all(color: t.line),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.p(
                            13.5,
                            FontWeight.w700,
                            dim ? t.muted : t.ink,
                          ),
                        ),
                      ),
                      if (group.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Flexible(child: _Badge(t, text: group)),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 34,
                    child: Text(
                      componentInfo[id]?.what ?? '',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: t
                          .p(11.5, FontWeight.w400, t.muted)
                          .copyWith(height: 1.5),
                    ),
                  ),
                  const Spacer(),
                  Container(height: 1, color: t.line),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: t.accent.withValues(alpha: .10),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: BannaIcon(
                          id,
                          size: 22,
                          color: t.accent,
                          fallbackIcon: componentInfo[id]?.icon,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'عرض المزيد',
                        style: t.p(11.5, FontWeight.w600, t.accent),
                      ),
                      const SizedBox(width: 5),
                      Text('←', style: t.p(12, FontWeight.w600, t.accent)),
                    ],
                  ),
                ],
              ),
            ),
            if (picked)
              PositionedDirectional(
                top: 10,
                end: 12,
                child: Container(
                  width: 16,
                  height: 16,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: t.accent,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DashTick(color: t.panel, size: 9),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The small pill beside a name: the feature's own group, as in the
/// reference's NEW badge.
class _Badge extends StatelessWidget {
  const _Badge(this.t, {required this.text, this.on = false});

  final Dash t;
  final String text;
  final bool on;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: on ? t.accent.withValues(alpha: .18) : t.field,
      borderRadius: BorderRadius.circular(4),
    ),
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: t.p(10.5, FontWeight.w600, on ? t.ink : t.muted),
    ),
  );
}

/// The detail sheet: the name, a row of small badges, the description, one
/// action, arrows to walk the list, and the feature's mark beside it.
class _Sheet extends StatelessWidget {
  const _Sheet(
    this.t, {
    required this.ids,
    required this.index,
    required this.nameOf,
    required this.groupOf,
    required this.picked,
    required this.locked,
    required this.required,
    required this.needs,
    required this.onToggle,
    required this.onMove,
  });

  final Dash t;
  final List<String> ids;
  final int index;
  final String Function(String) nameOf;
  final String Function(String) groupOf;
  final bool Function(String) picked;
  final bool Function(String) locked;
  final bool Function(String) required;
  final String? Function(String) needs;
  final ValueChanged<String> onToggle;
  final ValueChanged<int> onMove;

  @override
  Widget build(BuildContext context) {
    final id = ids[index];
    final isPicked = picked(id);
    final isLocked = locked(id);
    final isRequired = required(id);
    final blocked = isLocked || isRequired;
    final narrow = MediaQuery.sizeOf(context).width < 700;
    final badges = Row(
      children: [
        _Badge(t, text: groupOf(id)),
        if (isRequired) ...[
          const SizedBox(width: 6),
          _Badge(t, text: 'إلزامي', on: true),
        ] else if (isLocked) ...[
          const SizedBox(width: 6),
          _Badge(t, text: 'يتطلب ${needs(id) ?? 'فيتشر تاني'}', on: true),
        ],
        const Spacer(),
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => Navigator.of(context).maybePop(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Text('إغلاق', style: t.p(12, FontWeight.w600, t.muted)),
            ),
          ),
        ),
      ],
    );
    final text = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(nameOf(id), style: t.a(19)),
        const SizedBox(height: 8),
        badges,
        const SizedBox(height: 12),
        Text(
          componentInfo[id]?.what ?? '',
          style: t.p(12.5, FontWeight.w400, t.muted).copyWith(height: 1.7),
        ),
        const SizedBox(height: 16),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: DashPrimaryButton(
            t,
            label: isPicked ? 'شيل من التطبيق' : 'أضف للتطبيق',
            onTap: () {
              if (!blocked) onToggle(id);
            },
            enabled: !blocked,
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _Arrow(
              t,
              glyph: '›',
              onTap: index > 0 ? () => onMove(index - 1) : null,
            ),
            const SizedBox(width: 10),
            _Arrow(
              t,
              glyph: '‹',
              onTap: index < ids.length - 1 ? () => onMove(index + 1) : null,
            ),
          ],
        ),
        if (blocked) ...[
          const SizedBox(height: 8),
          Text(
            isRequired
                ? 'إلزامي: بيدخل مع الفيتشرز اللي بتطلبه.'
                : 'محتاج ${needs(id) ?? 'فيتشر تاني'} الأول.',
            style: t.p(11, FontWeight.w400, t.muted),
          ),
        ],
      ],
    );
    final mark = Container(
      width: narrow ? 64 : 140,
      height: narrow ? 64 : 140,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: t.accent.withValues(alpha: .08),
        borderRadius: BorderRadius.circular(8),
      ),
      child: BannaIcon(
        id,
        size: narrow ? 30 : 52,
        color: t.accent,
        fallbackIcon: componentInfo[id]?.icon,
      ),
    );
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 620),
        child: Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: t.panel,
            border: Border.all(color: t.line),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DefaultTextStyle.merge(
            style: const TextStyle(decoration: TextDecoration.none),
            child: narrow
                ? Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: mark,
                      ),
                      const SizedBox(height: 14),
                      text,
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: text),
                      const SizedBox(width: 18),
                      mark,
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _Arrow extends StatelessWidget {
  const _Arrow(this.t, {required this.glyph, this.onTap});

  final Dash t;
  final String glyph;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      child: Container(
        width: 34,
        height: 34,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: t.line),
        ),
        child: Text(
          glyph,
          style: t.p(16, FontWeight.w600, onTap == null ? t.muted : t.ink),
        ),
      ),
    ),
  );
}
