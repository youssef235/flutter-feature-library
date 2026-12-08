import 'package:material_ui/material_ui.dart';

import '../../apps_store.dart';
import 'shell.dart';

/// سجل النشاط: the events the device already recorded for this owner, newest
/// first. Every row is an [ActivityEntry] the store wrote when something
/// happened, so the screen never invents an event it did not see.
class DashAuditPage extends StatefulWidget {
  const DashAuditPage({super.key, required this.t, required this.store});

  final Dash t;
  final AppsStore store;

  @override
  State<DashAuditPage> createState() => _DashAuditPageState();
}

class _DashAuditPageState extends State<DashAuditPage> {
  /// The filter the person picked, or null for everything.
  String? _kind;

  static const _kinds = <String, String>{
    'added': 'إضافة',
    'edited': 'تعديل',
    'settings': 'إعدادات',
    'building': 'بناء',
    'ready': 'جاهز',
    'failed': 'فشل',
    'cancel': 'إلغاء',
  };

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final all = widget.store.activity;
    final present = <String>[
      for (final kind in _kinds.keys)
        if (all.any((e) => e.kind == kind)) kind,
    ];
    final rows = _kind == null
        ? all
        : all.where((e) => e.kind == _kind).toList();
    // The shell already puts this page inside a scroll view, so the page lays
    // itself out as a plain column: a ListView here would get an unbounded
    // height and throw, which is how this screen came up blank on the live
    // site (8 Dec).
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('سجل النشاط', style: t.a(19, FontWeight.w700)),
        const SizedBox(height: 6),
        Text(
          all.isEmpty
              ? 'لسه مفيش حدث متسجل على الجهاز.'
              : '${dashDigits('${all.length}')} حدث محفوظ على الجهاز، الأحدث الأول.',
          style: t.p(11.5, FontWeight.w500, t.muted),
        ),
        if (present.isNotEmpty) ...[
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _chip(t, 'الكل', _kind == null, () {
                setState(() => _kind = null);
              }),
              for (final kind in present)
                _chip(t, _kinds[kind]!, _kind == kind, () {
                  setState(() => _kind = kind);
                }),
            ],
          ),
        ],
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: t.panel,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: t.line),
          ),
          child: rows.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(22),
                  child: Text(
                    all.isEmpty
                        ? 'أول ما تعمل تطبيق أو تعدّل حاجة، هتلاقي الحدث هنا.'
                        : 'مفيش حدث من النوع ده.',
                    style: t.p(11.5, FontWeight.w500, t.muted),
                  ),
                )
              : Column(
                  children: [
                    for (var i = 0; i < rows.length; i++)
                      _row(t, rows[i], last: i == rows.length - 1),
                  ],
                ),
        ),
      ],
    );
  }

  Widget _chip(Dash t, String label, bool on, VoidCallback onTap) =>
      GestureDetector(
        key: Key('audit.filter.$label'),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: on ? t.accent : t.field,
            borderRadius: BorderRadius.circular(9),
            border: Border.all(color: on ? t.accent : t.line),
          ),
          child: Text(
            label,
            style: t.p(
              11,
              FontWeight.w700,
              on ? const Color(0xFFFFFFFF) : t.ink,
            ),
          ),
        ),
      );

  Widget _row(Dash t, ActivityEntry entry, {required bool last}) {
    final label = _kinds[entry.kind] ?? entry.kind;
    return Container(
      key: Key('audit.row.${entry.at}'),
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        border: last
            ? null
            : Border(bottom: BorderSide(color: t.line)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 8,
            height: 8,
            margin: const EdgeInsets.only(top: 6),
            decoration: BoxDecoration(
              color: _dot(t, entry.kind),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(entry.text, style: t.p(11.5, FontWeight.w600)),
                const SizedBox(height: 3),
                Text(
                  '$label · ${_when(entry.at)}',
                  style: t.p(11, FontWeight.w500, t.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _dot(Dash t, String kind) => switch (kind) {
    'failed' => const Color(0xFFE5484D),
    'building' => const Color(0xFFF5A524),
    'ready' => const Color(0xFF30A46C),
    _ => t.accent,
  };

  /// Local wall clock, Arabic-Indic digits: ٨‏/١٢ · ٥:٤٤ م
  String _when(int at) {
    final d = DateTime.fromMillisecondsSinceEpoch(at).toLocal();
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final m = d.minute.toString().padLeft(2, '0');
    final suffix = d.hour < 12 ? 'ص' : 'م';
    return dashDigits('${d.day}/${d.month} · $h:$m $suffix');
  }
}
