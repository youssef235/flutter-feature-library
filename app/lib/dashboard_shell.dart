import 'package:material_ui/material_ui.dart';

import 'apps_store.dart';
import 'dashboard_pages.dart';

/// One entry of an app's dashboard menu: a page the app's features declare,
/// with the name the owner chose (or the feature's own name).
class DashboardEntry {
  const DashboardEntry(this.page, this.label);

  final DashboardPage page;
  final String label;
}

/// Turns the pages of an app's features plus its saved `settings.dashboard`
/// ({order, hidden, labels}) into the menu the owner sees. Same rules as the
/// customizer: saved order first, pages it does not mention keep their place
/// after, hidden pages drop out, blank labels fall back to the feature's name.
List<DashboardEntry> resolveDashboard(
  List<DashboardPage> pages,
  Object? dashboard,
) {
  final custom = dashboard is Map ? dashboard : const {};
  List<String> strings(Object? v) =>
      v is List ? v.whereType<String>().toList() : const [];
  final order = strings(custom['order']);
  final hidden = strings(custom['hidden']).toSet();
  final labels = custom['labels'];
  final byId = {for (final p in pages) p.id: p};
  final ids = [
    ...order.where(byId.containsKey).toSet(),
    ...pages.map((p) => p.id).where((id) => !order.contains(id)),
  ];
  final out = <DashboardEntry>[];
  for (final id in ids) {
    if (hidden.contains(id)) continue;
    final page = byId[id]!;
    final text = labels is Map ? labels[id] : null;
    out.add(
      DashboardEntry(
        page,
        text is String && text.trim().isNotEmpty ? text.trim() : page.label,
      ),
    );
  }
  return out;
}

/// The dashboard of any app: a menu built from the app's own features and a
/// body per page. [pageBuilder] draws a page; pages it returns null for show
/// the "not connected yet" state, so nothing pretends to have data.
class DashboardShell extends StatefulWidget {
  const DashboardShell({super.key, required this.app, this.pageBuilder});

  final AppProject app;
  final Widget? Function(BuildContext context, DashboardEntry entry)?
  pageBuilder;

  @override
  State<DashboardShell> createState() => _DashboardShellState();
}

class _DashboardShellState extends State<DashboardShell> {
  List<DashboardEntry>? _entries;
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    List<DashboardPage> pages;
    try {
      pages = await DashboardPages.forFeatures(widget.app.components);
    } catch (_) {
      pages = const [];
    }
    if (!mounted) return;
    setState(
      () =>
          _entries = resolveDashboard(pages, widget.app.settings['dashboard']),
    );
  }

  @override
  Widget build(BuildContext context) {
    final entries = _entries;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            'داشبورد ${widget.app.name}',
            key: const Key('shell.title'),
          ),
        ),
        body: entries == null
            ? const Center(child: CircularProgressIndicator())
            : entries.isEmpty
            ? const Center(
                child: Text(
                  'التطبيق ده مفيهوش ميزات ليها صفحات إدارة.',
                  key: Key('shell.none'),
                ),
              )
            : _body(context, entries),
      ),
    );
  }

  Widget _body(BuildContext context, List<DashboardEntry> entries) {
    final i = _index.clamp(0, entries.length - 1);
    final entry = entries[i];
    final wide = MediaQuery.sizeOf(context).width >= 700;
    final content =
        widget.pageBuilder?.call(context, entry) ??
        _NotConnected(
          key: Key('shell.empty.${entry.page.shortId}'),
          entry: entry,
        );
    final menu = [
      for (var k = 0; k < entries.length; k++)
        ListTile(
          key: Key('shell.item.${entries[k].page.shortId}'),
          selected: k == i,
          title: Text(entries[k].label),
          onTap: () => setState(() => _index = k),
        ),
    ];
    if (wide) {
      return Row(
        children: [
          SizedBox(width: 220, child: ListView(children: menu)),
          const VerticalDivider(width: 1),
          Expanded(child: content),
        ],
      );
    }
    return Column(
      children: [
        SizedBox(
          height: 56,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              for (var k = 0; k < entries.length; k++)
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 4,
                    vertical: 8,
                  ),
                  child: ChoiceChip(
                    key: Key('shell.item.${entries[k].page.shortId}'),
                    label: Text(entries[k].label),
                    selected: k == i,
                    onSelected: (_) => setState(() => _index = k),
                  ),
                ),
            ],
          ),
        ),
        Expanded(child: content),
      ],
    );
  }
}

class _NotConnected extends StatelessWidget {
  const _NotConnected({super.key, required this.entry});

  final DashboardEntry entry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(entry.label, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text(
              'الصفحة دي لسه مش متوصلة بـAPI التطبيق (${entry.page.collection}).',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
