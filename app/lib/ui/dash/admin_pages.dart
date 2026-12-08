import 'package:material_ui/material_ui.dart';

import '../../apps_store.dart';
import '../../owner_admin_api.dart';
import 'owner_pages.dart';
import 'shell.dart';
import 'store_pages.dart' show StoreMessage;

/// المتابعة: the four numbers the owner asks for first, then the newest orders.
/// Everything here is read from the app's own routes; nothing is estimated.
class DashOverviewPage extends StatefulWidget {
  const DashOverviewPage({
    super.key,
    required this.t,
    required this.app,
    required this.store,
  });

  final Dash t;
  final AppProject app;
  final AppsStore store;

  @override
  State<DashOverviewPage> createState() => _DashOverviewPageState();
}

class _DashOverviewPageState extends State<DashOverviewPage> {
  OwnerSummary? _summary;
  List<OwnerOrder> _latest = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final api = ownerApiOf(widget.store);
    if (api == null) {
      setState(() {
        _loading = false;
        _error = 'مفيش اتصال بالسيرفر من الشاشة دي.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final summary = await api.summary(widget.app.id);
      final orders = await api.orders(widget.app.id, size: 5);
      if (!mounted) return;
      setState(() {
        _summary = summary;
        _latest = orders.items;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = friendlyApiMessage(e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    if (_loading) return const Center(child: CircularProgressIndicator());
    final error = _error;
    if (error != null) {
      return StoreMessage(t: t, text: error, action: 'جرّب تاني', onAction: _load);
    }
    final s = _summary!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('المتابعة', style: t.a(19, FontWeight.w700)),
        const SizedBox(height: 6),
        Text(
          'أرقام التطبيق زي ما السيرفر راجعها دلوقتي.',
          style: t.p(11.5, FontWeight.w500, t.muted),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _Kpi(t: t, label: 'العملاء', value: s.customers, icon: Icons.group_outlined),
            _Kpi(t: t, label: 'الطلبات', value: s.orders, icon: Icons.receipt_long_outlined),
            _Kpi(t: t, label: 'الحجوزات', value: s.bookings, icon: Icons.calendar_month_outlined),
            _Kpi(t: t, label: 'المراجعات', value: s.reviews, icon: Icons.star_outline),
          ],
        ),
        const SizedBox(height: 22),
        Text('آخر الطلبات', style: t.p(12.5, FontWeight.w700)),
        const SizedBox(height: 8),
        if (_latest.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: t.panel,
              border: Border.all(color: t.line),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Text(
              'مفيش طلبات لسه على التطبيق ده.',
              style: t.p(11.5, FontWeight.w500, t.muted),
            ),
          )
        else
          OwnerTable(
            t: t,
            headers: const [
              (2, 'الطلب'),
              (2, 'النوع'),
              (2, 'الإجمالي'),
              (2, 'الحالة'),
              (3, 'اتعمل'),
            ],
            rows: [
              for (final o in _latest)
                OwnerRow(
                  t: t,
                  cells: [
                    ownerCell(t, _orDash(o.number), flex: 2, strong: true),
                    ownerCell(t, o.sourceLabel, flex: 2),
                    ownerCell(t, '${dashDigits('${o.total}')} ج', flex: 2),
                    ownerCell(t, _orDash(o.status), flex: 2),
                    ownerCell(t, _day(o.placedAt), flex: 3),
                  ],
                ),
            ],
          ),
      ],
    );
  }
}

String _orDash(String v) => v.isEmpty ? '—' : v;

/// `2026-12-01T20:15:00Z` → `١ ديسمبر`. The server's instant is shown as a
/// day, never invented into a time the dashboard did not read.
String _day(String iso) {
  final d = DateTime.tryParse(iso);
  if (d == null) return _orDash(iso);
  const months = [
    'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
    'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
  ];
  return '${dashDigits('${d.day}')} ${months[d.month - 1]}';
}

class _Kpi extends StatelessWidget {
  const _Kpi({
    required this.t,
    required this.label,
    required this.value,
    required this.icon,
  });

  final Dash t;
  final String label;
  final int value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 168,
    padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
    decoration: BoxDecoration(
      color: t.panel,
      border: Border.all(color: t.line),
      borderRadius: BorderRadius.circular(2),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 15, color: t.muted),
            const SizedBox(width: 7),
            Text(label, style: t.p(11, FontWeight.w500, t.muted)),
          ],
        ),
        const SizedBox(height: 8),
        Text(dashDigits('$value'), style: t.a(22, FontWeight.w700)),
      ],
    ),
  );
}
