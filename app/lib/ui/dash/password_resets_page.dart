import 'package:material_ui/material_ui.dart';

import '../../app_admin_family.dart';
import '../../apps_api.dart' show HttpAppsApi;
import '../../apps_store.dart';
import '../../password_resets_api.dart';
import 'shell.dart';
import 'store_pages.dart' show StoreMessage, storeErrorMessage, storeSnack;

/// استعادة كلمة المرور: the customers who asked for a new password from the
/// app, and the code the owner hands each one.
///
/// The platform sends no mail, so the customer's screen asks, and the owner
/// reads the code out. The server shows a code once: the dialog says so, and
/// the page never stores it.
class DashPasswordResetsPage extends StatefulWidget {
  const DashPasswordResetsPage({
    super.key,
    required this.t,
    required this.app,
    required this.store,
  });

  final Dash t;
  final AppProject app;
  final AppsStore store;

  @override
  State<DashPasswordResetsPage> createState() => _DashPasswordResetsPageState();
}

class _DashPasswordResetsPageState extends State<DashPasswordResetsPage> {
  List<PasswordResetRequest> _items = const [];
  bool _loading = true;
  bool _busy = false;
  String? _error;

  /// The families this app answers on, from its features: a mixed app has
  /// more than one, and its reset requests read the same from any of them —
  /// one list, shown once.
  List<String> get _families => adminFamiliesFor(
    widget.app.components,
    templateId: widget.app.template.id,
  );

  PasswordResetsApi? get _api {
    final api = widget.store.api;
    return api is HttpAppsApi ? PasswordResetsApi(api.client) : null;
  }

  @override
  void initState() {
    super.initState();
    _load();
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
      final items = await onAdminFamily(
        _families,
        (family) => api.list(family, widget.app.id),
      );
      if (!mounted) return;
      setState(() {
        _items = items;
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

  Future<void> _issue(PasswordResetRequest item) async {
    final api = _api;
    if (api == null || _busy) return;
    setState(() => _busy = true);
    try {
      final issued = await onAdminFamily(
        _families,
        (family) => api.issueCode(family, widget.app.id, item.userId),
      );
      if (!mounted) return;
      setState(() => _busy = false);
      await _showCode(item, issued);
      if (!mounted) return;
      await _load();
    } catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      storeSnack(context, storeErrorMessage(e));
    }
  }

  Future<void> _showCode(PasswordResetRequest item, IssuedResetCode issued) {
    final t = widget.t;
    return showDialog<void>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: t.panel,
          title: Text('كود تغيير كلمة المرور', style: t.a(16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(item.email, style: t.p(12.5, FontWeight.w500, t.muted)),
              const SizedBox(height: 12),
              Container(
                key: const Key('passwordReset.code'),
                padding: const EdgeInsets.symmetric(
                  vertical: 14,
                  horizontal: 18,
                ),
                decoration: BoxDecoration(
                  color: t.field,
                  border: Border.all(color: t.line),
                  borderRadius: BorderRadius.circular(2),
                ),
                child: Text(
                  issued.code,
                  textAlign: TextAlign.center,
                  style: t.a(24, FontWeight.w700),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'الكود ده بيظهر مرة واحدة بس. ابعته للعميل، وهو بيشتغل ١٥ دقيقة '
                'وبعدها لازم تعمل كود جديد.',
                style: t.p(11.5, FontWeight.w500, t.muted),
              ),
            ],
          ),
          actions: [
            TextButton(
              key: const Key('passwordReset.code.close'),
              onPressed: () => Navigator.of(ctx).pop(),
              child: Text('قفلت', style: t.p(12.5, FontWeight.w600, t.accent)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    if (_loading) return const Center(child: CircularProgressIndicator());
    final error = _error;
    if (error != null) {
      return StoreMessage(t: t, text: error, action: 'جرّب تاني', onAction: _load);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('استعادة كلمة المرور', style: t.a(19, FontWeight.w700)),
        const SizedBox(height: 6),
        Text(
          'العميل بيطلب كود من التطبيق، وانت بتعمله الكود هنا. مفيش إيميل '
          'بيتبعت، فالكود هو اللي بتوصله بنفسك.',
          style: t.p(11.5, FontWeight.w500, t.muted),
        ),
        const SizedBox(height: 16),
        if (_items.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: t.panel,
              border: Border.all(color: t.line),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Text(
              'مفيش طلبات استعادة لسه.',
              style: t.p(11.5, FontWeight.w500, t.muted),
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
                for (var i = 0; i < _items.length; i++)
                  _row(t, _items[i], last: i == _items.length - 1),
              ],
            ),
          ),
      ],
    );
  }

  Widget _row(Dash t, PasswordResetRequest item, {required bool last}) =>
      Container(
        key: Key('passwordReset.row.${item.userId}'),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        decoration: BoxDecoration(
          border: last ? null : Border(bottom: BorderSide(color: t.line)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.email.isEmpty ? '—' : item.email,
                    style: t.p(12.5, FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${item.statusLabel} · ${_when(item.requestedAt)}',
                    style: t.p(11, FontWeight.w500, t.muted),
                  ),
                ],
              ),
            ),
            if (item.attempts > 0)
              Text(
                'محاولات ${dashDigits('${item.attempts}')}',
                style: t.p(11, FontWeight.w500, t.muted),
              ),
            const SizedBox(width: 10),
            TextButton(
              key: Key('passwordReset.issue.${item.userId}'),
              onPressed: _busy || !item.canIssueCode
                  ? null
                  : () => _issue(item),
              child: Text(
                'اعمل كود',
                style: t.p(11.5, FontWeight.w600, t.accent),
              ),
            ),
          ],
        ),
      );

  /// The server sends an ISO instant; the owner reads Cairo wall time.
  static String _when(String? iso) {
    if (iso == null || iso.isEmpty) return '—';
    final at = DateTime.tryParse(iso);
    if (at == null) return '—';
    final l = at.toLocal();
    String two(int v) => v.toString().padLeft(2, '0');
    return dashDigits('${l.year}/${two(l.month)}/${two(l.day)} '
        '${two(l.hour)}:${two(l.minute)}');
  }
}
