import 'package:material_ui/material_ui.dart';

import '../../apps_store.dart';
import '../../app_admin_family.dart';
import '../../store_admin_api.dart';
import '../pui.dart';
import 'shell.dart';
import 'store_pages.dart';

/// صفحة الإشعارات: the compose card on top, the history under it. The send
/// answer is reported as the server describes it, never as a bare «تم».
class DashStoreNotificationsPage extends StatefulWidget {
  const DashStoreNotificationsPage({
    super.key,
    required this.t,
    required this.app,
    required this.store,
  });

  final Dash t;
  final AppProject app;
  final AppsStore store;

  @override
  State<DashStoreNotificationsPage> createState() =>
      _DashStoreNotificationsPageState();
}

class _DashStoreNotificationsPageState
    extends State<DashStoreNotificationsPage> {
  static const _size = 20;

  final _title = TextEditingController();
  final _body = TextEditingController();
  final Set<String> _open = {};

  List<StoreNotification> _items = const [];
  int _page = 0;
  int _total = 0;
  bool _loading = true;
  bool _sending = false;
  String? _error;
  String? _formError;

  StoreAdminApi? get _api => adminApiOf(widget.store);

  /// The families this app answers on, from its features. A mixed app has
  /// more than one (a store and a booking family), and the server refuses a
  /// family the app's features do not reach — so the first one it accepts is
  /// the one this page reads and writes. One inbox, once, for every kind.
  List<String> get _families => adminFamiliesFor(
    widget.app.components,
    templateId: widget.app.template.id,
  );

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final api = _api;
    if (api == null) {
      setState(() {
        _loading = false;
        _error = 'مش قادر أوصل للسيرفر. سجّل دخولك تاني.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final paged = await onAdminFamily(
        _families,
        (family) => api.notifications(
          widget.app.id,
          page: _page,
          size: _size,
          family: family,
        ),
      );
      if (!mounted) return;
      setState(() {
        _items = paged.items;
        _total = paged.total;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = storeErrorMessage(e);
      });
    }
  }

  Future<void> _send() async {
    final api = _api;
    if (api == null || _sending) return;
    final title = _title.text.trim();
    final body = _body.text.trim();
    if (title.isEmpty || body.isEmpty) {
      setState(() => _formError = 'العنوان والنص مطلوبين.');
      return;
    }
    setState(() {
      _sending = true;
      _formError = null;
    });
    try {
      final result = await onAdminFamily(
        _families,
        (family) => api.sendNotification(
          widget.app.id,
          title: title,
          body: body,
          family: family,
        ),
      );
      if (!mounted) return;
      _report(result);
      _title.clear();
      _body.clear();
      setState(() {
        _sending = false;
        _page = 0;
      });
      await _load();
    } catch (e) {
      if (!mounted) return;
      final message = storeErrorMessage(e);
      setState(() {
        _sending = false;
        if (storeErrorCode(e) == 'INVALID_NOTIFICATION') {
          _formError = message;
        }
      });
      if (storeErrorCode(e) != 'INVALID_NOTIFICATION') {
        storeSnack(context, message);
      }
    }
  }

  /// The three answers the spec writes, word for word, with the numbers the
  /// server sent.
  void _report(StoreSendResult r) {
    if (r.sent) {
      storeSnack(
        context,
        'تم الإرسال لـ ${dashDigits('${r.count}')} عميل '
        '(وصل منهم ${dashDigits('${r.accepted}')})',
        ok: true,
      );
      return;
    }
    final message = switch (r.reason) {
      'NOTIFICATION_NO_DEVICES' =>
        'اتسجل في صندوق ${dashDigits('${r.count}')} عميل بس مفيش أجهزة مسجلة، '
            'محدش هيتوصله إشعار دلوقتي',
      'NOTIFICATION_NOT_DELIVERED' =>
        'مفيش إشعار اتقبل من ${dashDigits('${r.devices}')} جهاز مسجل',
      _ => 'مفيش إشعار اتقبل.',
    };
    _amber(message);
  }

  void _amber(String message) {
    final t = widget.t;
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF8A5A00),
          duration: const Duration(seconds: 5),
          content: Text(
            message,
            style: t.p(12.5, FontWeight.w400, const Color(0xFFFFFFFF)),
          ),
        ),
      );
  }

  static String _date(DateTime? d) {
    if (d == null) return '—';
    final l = d.toLocal();
    String two(int v) => v < 10 ? '0$v' : '$v';
    return dashDigits(
      '${l.year}/${two(l.month)}/${two(l.day)} ${two(l.hour)}:${two(l.minute)}',
    );
  }

  static String _shortId(String id) =>
      id.length <= 8 ? id : '${id.substring(0, 8)}…';

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: t.panel,
            border: Border.all(color: t.line),
            borderRadius: BorderRadius.circular(2),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('إشعار جديد', style: t.a(16)),
              const SizedBox(height: 14),
              StoreField(
                t: t,
                label: 'العنوان',
                controller: _title,
                error: _formError,
                required: true,
              ),
              const SizedBox(height: 14),
              StoreField(
                t: t,
                label: 'النص',
                controller: _body,
                multiline: true,
                required: true,
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  PuiButton(
                    label: 'إرسال للكل',
                    onPressed: _sending ? null : _send,
                    loading: _sending,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'بيتبعت لكل عميل عنده التطبيق ده.',
                      style: t.p(11.5, FontWeight.w400, t.muted),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text('اللي اتبعت', style: t.a(15)),
        const SizedBox(height: 10),
        if (_loading)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 30),
            child: Center(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: t.accent),
              ),
            ),
          )
        else if (_error != null)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: t.panel,
              border: Border.all(color: const Color(0xFF8C1D18)),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Column(
              children: [
                Text(
                  _error!,
                  style: t.p(12.5, FontWeight.w400, const Color(0xFF8C1D18)),
                ),
                const SizedBox(height: 12),
                PuiButton(label: 'جرّب تاني', onPressed: _load, ghost: true),
              ],
            ),
          )
        else ...[
          if (_items.isEmpty)
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: t.panel,
                border: Border.all(color: t.line),
                borderRadius: BorderRadius.circular(2),
              ),
              child: Text(
                'لسه مفيش إشعارات متبعتة',
                style: t.p(12.5, FontWeight.w400, t.muted),
              ),
            )
          else
            Container(
              decoration: BoxDecoration(
                color: t.panel,
                border: Border.all(color: t.line),
                borderRadius: BorderRadius.circular(2),
              ),
              child: Column(
                children: [
                  Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: t.field,
                      border: Border(bottom: BorderSide(color: t.line)),
                    ),
                    child: Row(
                      children: [
                        Expanded(flex: 3, child: _h(t, 'العنوان')),
                        Expanded(flex: 4, child: _h(t, 'النص')),
                        Expanded(flex: 2, child: _h(t, 'العميل')),
                        Expanded(flex: 2, child: _h(t, 'التاريخ')),
                        Expanded(flex: 1, child: _h(t, 'مقروء')),
                      ],
                    ),
                  ),
                  for (final n in _items)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        border: Border(bottom: BorderSide(color: t.line)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 3,
                            child: Text(
                              n.title,
                              style: t.p(12.5, FontWeight.w600, t.ink),
                            ),
                          ),
                          Expanded(
                            flex: 4,
                            child: InkWell(
                              onTap: () => setState(() {
                                if (!_open.remove(n.id)) _open.add(n.id);
                              }),
                              child: Text(
                                n.body,
                                maxLines: _open.contains(n.id) ? null : 2,
                                overflow: _open.contains(n.id)
                                    ? null
                                    : TextOverflow.ellipsis,
                                style: t.p(12, FontWeight.w400, t.muted),
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              _shortId(n.userId),
                              style: t.p(11.5, FontWeight.w400, t.muted),
                            ),
                          ),
                          Expanded(
                            flex: 2,
                            child: Text(
                              _date(n.createdAt),
                              style: t.p(11.5, FontWeight.w400, t.muted),
                            ),
                          ),
                          Expanded(
                            flex: 1,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: n.read
                                    ? t.accent.withValues(alpha: .12)
                                    : t.shade,
                                borderRadius: BorderRadius.circular(2),
                              ),
                              child: Text(
                                n.read ? 'مقروء' : 'لسه',
                                textAlign: TextAlign.center,
                                style: t.p(
                                  11,
                                  FontWeight.w600,
                                  n.read ? t.accent : t.muted,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 12),
          StorePager(
            t: t,
            page: _page,
            size: _size,
            total: _total,
            onPage: (p) {
              setState(() => _page = p);
              _load();
            },
          ),
        ],
      ],
    );
  }

  Widget _h(Dash t, String s) =>
      Text(s, style: t.p(11.5, FontWeight.w600, t.muted));
}
