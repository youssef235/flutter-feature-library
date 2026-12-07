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
    MaterialPageRoute<void>(builder: (_) => AccountPage(store: widget.store, features: widget.features)),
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
                  rows: _rows(),
                  nameOf: _name,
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

  static const String _art = 'assets/banner/features-banner.jpg';

  /// The art's own shape. The band follows it, so the drawing is never cut.
  static const double _ratio = 1600 / 533;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final width = box.maxWidth;
      final natural = width / _ratio;
      // Up to 260 tall the band keeps the art's ratio and fills the width.
      // Past that a full-width band would be taller than the screen deserves,
      // so the height is capped and the art is fitted whole instead of cut.
      final capped = natural > 260;
      return SizedBox(
        height: capped ? 260 : natural,
        width: width,
        child: ClipRect(
          child: Image.asset(
            _art,
            fit: capped ? BoxFit.contain : BoxFit.cover,
            alignment: AlignmentDirectional.centerStart,
            filterQuality: FilterQuality.medium,
          ),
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
    final chips = [
      for (final e in counts.entries)
        Padding(
          padding: const EdgeInsetsDirectional.only(end: 7),
          child: DashChip(
            t,
            label: e.key,
            count: e.value,
            active: group == e.key,
            onTap: () => onGroup(e.key),
          ),
        ),
    ];
    final field = Container(
      width: narrow ? double.infinity : 260,
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(border: Border.all(color: t.line)),
      child: Row(
        children: [
          BannaIcon('catalog', size: 15, color: t.muted),
          const SizedBox(width: 9),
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
    if (narrow) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          field,
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: chips),
          ),
        ],
      );
    }
    // One group at the start of the row: the chips, then the field beside
    // them. Splitting them to the two edges left a dead gap in the middle.
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Flexible(
            child: Wrap(spacing: 7, runSpacing: 7, children: chips),
          ),
          const SizedBox(width: 16),
          field,
        ],
      ),
    );
  }
}

/// How many of the template's features are on, out of how many it allows.
/// It counts the same set the rows draw, so it can never disagree with the
/// ticks under it.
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

class _Grid extends StatelessWidget {
  const _Grid(
    this.t, {
    required this.rows,
    required this.nameOf,
    required this.picked,
    required this.locked,
    required this.required,
    required this.needs,
    required this.onOpen,
  });

  final Dash t;
  final List<(String, List<String>)> rows;
  final String Function(String) nameOf;
  final Set<String> picked;
  final bool Function(String) locked;
  final bool Function(String) required;
  final String? Function(String) needs;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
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
        final columns = box.maxWidth >= 1100 ? 3 : (box.maxWidth >= 700 ? 2 : 1);
        const gap = 14.0;
        final cardWidth = (box.maxWidth - gap * (columns - 1)) / columns;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (title, items) in rows) ...[
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 18, bottom: 10),
                child: Row(
                  children: [
                    Text(
                      title,
                      style: t
                          .p(11, FontWeight.w600, t.muted)
                          .copyWith(letterSpacing: 0.8, height: 1.2),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      dashDigits('${items.length}'),
                      style: t.p(11, FontWeight.w400, t.muted),
                    ),
                  ],
                ),
              ),
              Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final id in items)
                    SizedBox(
                      width: cardWidth,
                      height: 162,
                      child: _Card(
                        t,
                        id: id,
                        name: nameOf(id),
                        picked: picked.contains(id),
                        locked: locked(id),
                        required: required(id),
                        needs: needs(id),
                        onTap: () => onOpen(id),
                      ),
                    ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

/// One feature as a card: the icon, the name with its constraint badge, one
/// line about it, and a way into the detail sheet. The card itself carries
/// the selected look; the change happens in the sheet, so a tap never
/// half-selects something the person did not read.
class _Card extends StatelessWidget {
  const _Card(
    this.t, {
    required this.id,
    required this.name,
    required this.picked,
    required this.locked,
    required this.required,
    required this.needs,
    required this.onTap,
  });

  final Dash t;
  final String id;
  final String name;
  final bool picked;
  final bool locked;
  final bool required;
  final String? needs;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dim = locked && !picked;
    final badge = required
        ? 'إلزامي'
        : (locked ? (needs == null ? 'مقفول' : 'يتطلب $needs') : null);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: picked ? t.field : t.panel,
            border: Border.all(color: picked ? t.ink : t.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: picked ? t.ink : t.field,
                      borderRadius: BorderRadius.circular(2),
                    ),
                    child: BannaIcon(
                      id,
                      size: 17,
                      color: picked ? t.bg : (dim ? t.muted : t.ink),
                      fallbackIcon: componentInfo[id]?.icon,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.p(13, FontWeight.w600, dim ? t.muted : t.ink),
                        ),
                        if (badge != null) ...[
                          const SizedBox(height: 4),
                          _Badge(t, text: badge, on: required),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                componentInfo[id]?.what ?? '',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: t.p(11.5, FontWeight.w400, t.muted).copyWith(height: 1.5),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.only(top: 10),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: t.line)),
                ),
                child: Row(
                  children: [
                    Text(
                      'التفاصيل',
                      style: t.p(11, FontWeight.w600, t.ink),
                    ),
                    const SizedBox(width: 6),
                    Text('‹', style: t.p(13, FontWeight.w600, t.ink)),
                    const Spacer(),
                    Text(
                      picked ? 'مضاف' : (locked ? 'مقفول' : 'متاح'),
                      style: t.p(
                        11,
                        picked ? FontWeight.w600 : FontWeight.w400,
                        picked ? t.ink : t.muted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The small pill beside a name: the constraint state, not a decoration.
class _Badge extends StatelessWidget {
  const _Badge(this.t, {required this.text, this.on = false});

  final Dash t;
  final String text;
  final bool on;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
    decoration: BoxDecoration(
      color: on ? t.accent.withValues(alpha: .12) : t.field,
      borderRadius: BorderRadius.circular(2),
    ),
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: t.p(11, FontWeight.w600, on ? t.accent : t.muted),
    ),
  );
}

/// The detail sheet: what the feature is, where it stands, one action, and
/// arrows to walk the list without closing it.
class _Sheet extends StatelessWidget {
  const _Sheet(
    this.t, {
    required this.ids,
    required this.index,
    required this.nameOf,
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
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: Container(
          margin: const EdgeInsets.all(16),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: t.panel,
            border: Border.all(color: t.line),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(nameOf(id), style: t.a(19))),
                  Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: () => Navigator.of(context).maybePop(),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 6,
                        ),
                        child: Text(
                          'إغلاق',
                          style: t.p(12, FontWeight.w600, t.muted),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              _Badge(
                t,
                text: isRequired
                    ? 'إلزامي'
                    : (isLocked
                          ? (needs(id) == null ? 'مقفول' : 'يتطلب ${needs(id)}')
                          : (isPicked ? 'مضاف للتطبيق' : 'متاح')),
                on: isRequired,
              ),
              const SizedBox(height: 14),
              Text(
                componentInfo[id]?.what ?? '',
                style: t.p(12.5, FontWeight.w400, t.muted).copyWith(height: 1.7),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: DashPrimaryButton(
                      t,
                      // A disabled button that still says «شيل» reads as a
                      // dead control; the label says why it cannot move.
                      label: isRequired
                          ? 'إلزامي — بيدخل مع غيره'
                          : (isLocked
                                ? 'محتاج ${needs(id) ?? 'فيتشر تاني'}'
                                : (isPicked
                                      ? 'شيل من التطبيق'
                                      : 'أضف للتطبيق')),
                      onTap: () {
                        if (!blocked) onToggle(id);
                      },
                      enabled: !blocked,
                    ),
                  ),
                  const SizedBox(width: 10),
                  _Arrow(
                    t,
                    glyph: '›',
                    onTap: index > 0 ? () => onMove(index - 1) : null,
                  ),
                  const SizedBox(width: 6),
                  _Arrow(
                    t,
                    glyph: '‹',
                    onTap: index < ids.length - 1
                        ? () => onMove(index + 1)
                        : null,
                  ),
                ],
              ),
            ],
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
        width: 38,
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(border: Border.all(color: t.line)),
        child: Text(
          glyph,
          style: t.p(16, FontWeight.w600, onTap == null ? t.muted : t.ink),
        ),
      ),
    ),
  );
}
