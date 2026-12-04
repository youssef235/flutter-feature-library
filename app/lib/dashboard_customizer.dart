import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import 'apps_store.dart';
import 'dashboard_pages.dart';
import 'soft_field.dart';

/// The app owner's own dashboard, page by page: which pages show, in what
/// order, and what each is called. Saved on the app, so every app has its own
/// dashboard and the dashboard build reads it from there.
class DashboardCustomizer extends StatefulWidget {
  const DashboardCustomizer({
    super.key,
    required this.store,
    required this.app,
  });

  final AppsStore store;
  final AppProject app;

  @override
  State<DashboardCustomizer> createState() => _DashboardCustomizerState();
}

class _DashboardCustomizerState extends State<DashboardCustomizer> {
  List<DashboardPage>? _pages;
  final List<String> _order = [];
  final Set<String> _hidden = {};
  final Map<String, TextEditingController> _labels = {};
  bool _saving = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in _labels.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    List<DashboardPage> pages;
    try {
      pages = await DashboardPages.forFeatures(widget.app.components);
    } catch (_) {
      pages = const [];
    }
    if (!mounted) return;
    final saved = widget.app.settings['dashboard'];
    final custom = saved is Map ? saved : const {};
    final savedOrder = (custom['order'] as List?)?.whereType<String>() ?? [];
    final savedHidden = (custom['hidden'] as List?)?.whereType<String>() ?? [];
    final savedLabels = custom['labels'];
    final ids = pages.map((p) => p.id).toSet();
    setState(() {
      _pages = pages;
      _order
        ..clear()
        ..addAll([
          ...savedOrder.where(ids.contains),
          ...pages.map((p) => p.id).where((id) => !savedOrder.contains(id)),
        ]);
      _hidden
        ..clear()
        ..addAll(savedHidden.where(ids.contains));
      for (final page in pages) {
        final text = savedLabels is Map ? savedLabels[page.id] : null;
        _labels[page.id] = TextEditingController(
          text: text is String ? text : '',
        );
      }
    });
  }

  DashboardPage _page(String id) => _pages!.firstWhere((p) => p.id == id);

  void _move(String id, int delta) {
    final i = _order.indexOf(id);
    final j = i + delta;
    if (i < 0 || j < 0 || j >= _order.length) return;
    setState(() {
      _order
        ..removeAt(i)
        ..insert(j, id);
      _saved = false;
    });
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await widget.store.setDashboard(
        widget.app.id,
        order: _order,
        hidden: _hidden.toList(),
        labels: {
          for (final e in _labels.entries) e.key: e.value.text,
        },
      );
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saved = true;
      });
    } on AppsFailure {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(
        const SnackBar(content: Text('مقدرتش أحفظ لوحة التحكم، جرّب تاني')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final pages = _pages;
    // Nothing while the page list loads: a spinner here would keep every
    // page around it animating forever.
    if (pages == null) return const SizedBox.shrink();
    if (pages.isEmpty) {
      return Container(
        key: const Key('dashboard.none'),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Midnight.glass,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Midnight.line),
        ),
        child: Text(
          'مفيش صفحات إدارة للتطبيق ده لسه. لوحة التحكم بتتبني من المكوّنات اللي بتضيفها.',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 12.5,
            height: 1.5,
            color: Midnight.muted,
          ),
        ),
      );
    }
    return Container(
      key: const Key('dashboard.card'),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Midnight.glass,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Midnight.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'لوحة التحكم',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Midnight.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'اختار الصفحات اللي تظهر في لوحة تحكم تطبيقك، وترتيبها، والاسم اللي يظهر عليها.',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 11.5,
              height: 1.5,
              color: Midnight.muted,
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < _order.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            _row(i),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              FilledButton(
                key: const Key('dashboard.save'),
                onPressed: _saving ? null : _save,
                child: Text(_saving ? 'بيتحفظ…' : 'احفظ لوحة التحكم'),
              ),
              const SizedBox(width: 10),
              if (_saved)
                Text(
                  'اتحفظت',
                  key: const Key('dashboard.saved'),
                  style: TextStyle(
                    fontFamily: 'Cairo',
                    fontSize: 12,
                    color: Midnight.muted,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _row(int index) {
    final id = _order[index];
    final page = _page(id);
    final shown = !_hidden.contains(id);
    return Container(
      key: Key('dashboard.row.${page.shortId}'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Midnight.bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Midnight.line),
      ),
      child: Row(
        children: [
          Text(
            '${index + 1}',
            style: TextStyle(
              fontFamily: 'Cairo',
              fontSize: 12,
              color: Midnight.muted,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              key: Key('dashboard.label.${page.shortId}'),
              controller: _labels[id],
              onChanged: (_) {
                if (_saved) setState(() => _saved = false);
              },
              style: TextStyle(fontFamily: 'Cairo', fontSize: 12.5),
              decoration: InputDecoration(
                isDense: true,
                hintText: page.label,
                hintStyle: TextStyle(
                  fontFamily: 'Cairo',
                  fontSize: 12.5,
                  color: Midnight.muted,
                ),
                border: softFieldBorder,
              ),
            ),
          ),
          IconButton(
            key: Key('dashboard.up.${page.shortId}'),
            tooltip: 'اطلع',
            onPressed: index == 0 ? null : () => _move(id, -1),
            icon: const Icon(Icons.arrow_upward, size: 18),
          ),
          IconButton(
            key: Key('dashboard.down.${page.shortId}'),
            tooltip: 'انزل',
            onPressed: index == _order.length - 1 ? null : () => _move(id, 1),
            icon: const Icon(Icons.arrow_downward, size: 18),
          ),
          Switch(
            key: Key('dashboard.show.${page.shortId}'),
            value: shown,
            onChanged: (v) => setState(() {
              v ? _hidden.remove(id) : _hidden.add(id);
              _saved = false;
            }),
          ),
        ],
      ),
    );
  }
}
