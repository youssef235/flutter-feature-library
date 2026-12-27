import 'package:material_ui/material_ui.dart';

import '../../apps_store.dart';
import '../../store_admin_api.dart';
import '../pui.dart';
import 'shell.dart';
import 'store_pages.dart';

/// صفحة إعدادات الدفع: the app's own Paymob keys. A stored value never comes
/// back from the server, so a field shows whether it is set and its last four
/// characters, and an empty box means «متغيّرش».
class DashStorePaymentsPage extends StatefulWidget {
  const DashStorePaymentsPage({
    super.key,
    required this.t,
    required this.app,
    required this.store,
  });

  final Dash t;
  final AppProject app;
  final AppsStore store;

  @override
  State<DashStorePaymentsPage> createState() => _DashStorePaymentsPageState();
}

class _DashStorePaymentsPageState extends State<DashStorePaymentsPage> {
  static const _fields = <(String, String)>[
    ('secretKey', 'المفتاح السري'),
    ('publicKey', 'المفتاح العام'),
    ('integrationId', 'Integration ID'),
    ('hmacSecret', 'HMAC Secret'),
  ];

  final Map<String, TextEditingController> _typed = {
    for (final (key, _) in _fields) key: TextEditingController(),
  };

  PaymentSettingsView? _view;
  bool _loading = true;
  bool _saving = false;
  bool _testing = false;
  bool _readOnly = false;
  String? _error;

  StoreAdminApi? get _api => adminApiOf(widget.store);
  String? get _uid => widget.store.userId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    for (final c in _typed.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _load() async {
    final api = _api;
    final uid = _uid;
    if (api == null || uid == null) {
      setState(() {
        _loading = false;
        _error = 'تعذّر الوصول إلى السيرفر. سجّل دخولك مجددًا.';
        _readOnly = true;
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final view = await api.paymentSettings(uid, widget.app.id);
      if (!mounted) return;
      setState(() {
        _view = view;
        _loading = false;
        _readOnly = false;
      });
    } catch (e) {
      if (!mounted) return;
      final code = storeErrorCode(e);
      setState(() {
        _loading = false;
        _error = storeErrorMessage(e);
        _readOnly = code == 'NOT_APP_OWNER';
      });
    }
  }

  /// Only what the person typed is sent; an empty box keeps the stored value.
  Map<String, String> _values() => {
    for (final e in _typed.entries)
      if (e.value.text.trim().isNotEmpty) e.key: e.value.text.trim(),
  };

  Future<void> _save() async {
    final api = _api;
    final uid = _uid;
    if (api == null || uid == null || _saving) return;
    final values = _values();
    if (values.isEmpty) {
      storeSnack(context, 'لا يوجد جديد يُحفظ.');
      return;
    }
    setState(() => _saving = true);
    try {
      final view = await api.savePaymentSettings(uid, widget.app.id, values);
      if (!mounted) return;
      for (final c in _typed.values) {
        c.clear();
      }
      setState(() {
        _view = view;
        _saving = false;
      });
      storeSnack(context, 'تم حفظ مفاتيح الدفع', ok: true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      storeSnack(context, storeErrorMessage(e));
    }
  }

  Future<void> _test() async {
    final api = _api;
    final uid = _uid;
    if (api == null || uid == null || _testing) return;
    setState(() => _testing = true);
    try {
      final result = await api.testPaymentSettings(
        uid,
        widget.app.id,
        _values(),
      );
      if (!mounted) return;
      setState(() => _testing = false);
      if (result.ok) {
        storeSnack(context, 'الاتصال شغال', ok: true);
      } else {
        storeSnack(
          context,
          'الاتصال فشل: ${result.message.isEmpty ? 'رفض البوابة (${result.status})' : result.message}',
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _testing = false);
      storeSnack(context, storeErrorMessage(e));
    }
  }

  Future<void> _clear() async {
    final api = _api;
    final uid = _uid;
    if (api == null || uid == null) return;
    final yes = await storeConfirm(
      context,
      title: 'مسح مفاتيح الدفع؟ سيعود التطبيق إلى مفاتيح السيرفر',
      confirm: 'مسح',
    );
    if (!yes || !mounted) return;
    setState(() => _saving = true);
    try {
      await api.clearPaymentSettings(uid, widget.app.id);
      if (!mounted) return;
      storeSnack(context, 'تم مسح المفاتيح', ok: true);
      await _load();
    } catch (e) {
      if (!mounted) return;
      storeSnack(context, storeErrorMessage(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    if (_loading) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: t.accent),
          ),
        ),
      );
    }
    final view = _view;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (view != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: t.shade,
              borderRadius: BorderRadius.circular(2),
            ),
            child: Text(
              [
                view.source == 'app'
                    ? 'هذا التطبيق يدفع بمفاتيحه'
                    : 'هذا التطبيق يدفع بمفاتيح السيرفر',
                if (view.provider != null && view.provider!.isNotEmpty)
                  'البوابة ${view.provider}',
                if (view.mode != null && view.mode!.isNotEmpty)
                  view.mode == 'live' ? 'وضع حقيقي' : 'وضع تجريبي',
              ].join(' · '),
              style: t.p(11.5, FontWeight.w400, t.muted),
            ),
          ),
        if (_error != null) ...[
          const SizedBox(height: 10),
          Text(
            _error!,
            style: t.p(12, FontWeight.w400, const Color(0xFF8C1D18)),
          ),
        ],
        const SizedBox(height: 16),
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
              Text('مفاتيح Paymob', style: t.a(16)),
              const SizedBox(height: 6),
              Text(
                'هذه المفاتيح لحساب Paymob الخاص بك، وتُخزَّن مشفّرة ولا تظهر مجددًا بعد الحفظ',
                style: t.p(11.5, FontWeight.w400, t.muted),
              ),
              const SizedBox(height: 18),
              for (final (key, label) in _fields) ...[
                _Field(
                  t: t,
                  label: label,
                  controller: _typed[key]!,
                  status:
                      view?.field(key) ??
                      const PaymentFieldStatus(configured: false, last4: null),
                  enabled: !_readOnly && !_saving,
                ),
                const SizedBox(height: 14),
              ],
              const SizedBox(height: 6),
              Row(
                children: [
                  PuiButton(
                    label: 'حفظ',
                    onPressed: _readOnly || _saving ? null : _save,
                    loading: _saving,
                  ),
                  const SizedBox(width: 10),
                  PuiButton(
                    label: 'اختبار الاتصال',
                    onPressed: _readOnly || _testing ? null : _test,
                    loading: _testing,
                    ghost: true,
                  ),
                  const SizedBox(width: 10),
                  PuiButton(
                    label: 'مسح المفاتيح',
                    onPressed: _readOnly || _saving ? null : _clear,
                    ghost: true,
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Field extends StatelessWidget {
  const _Field({
    required this.t,
    required this.label,
    required this.controller,
    required this.status,
    required this.enabled,
  });

  final Dash t;
  final String label;
  final TextEditingController controller;
  final PaymentFieldStatus status;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final state = status.configured
        ? 'مضبوط ••••${status.last4 ?? ''}'
        : 'غير مضبوط';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Text(label, style: t.p(11.5, FontWeight.w600, t.ink)),
            const SizedBox(width: 8),
            Text(
              state,
              style: t.p(
                11,
                FontWeight.w400,
                status.configured ? t.accent : t.muted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: t.field,
            border: Border.all(color: t.line),
            borderRadius: BorderRadius.circular(2),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          // Both key boxes named themselves by the same hint, so a screen
          // reader could not tell the secret key from the public one
          // (measured on the live dashboard).
          child: Semantics(
            label: label,
            child: TextField(
              controller: controller,
              enabled: enabled,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              style: t.p(12.5, FontWeight.w400, t.ink),
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                hintText: status.configured
                    ? 'سيبه فاضي ومتغيّرش'
                    : 'الصق القيمة هنا',
                hintStyle: t.p(12, FontWeight.w400, t.muted),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
