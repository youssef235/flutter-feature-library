import 'package:material_ui/material_ui.dart';

import 'apps_api.dart';
import 'apps_store.dart';
import 'ui/pui.dart';

/// Atelier fields: square, hairline, on the flat surface.
const OutlineInputBorder _fieldBorder = OutlineInputBorder(
  borderRadius: BorderRadius.all(Radius.circular(2)),
  borderSide: BorderSide(color: Pui.line),
);

/// The owner's own Paymob keys: typed here, checked here, and saved on the
/// server against the owner's account (not per app). The server answers only
/// the last four characters of each key, so a saved key can be confirmed but
/// never read back. A field left empty keeps the value already saved.
class PaymobSetupCard extends StatefulWidget {
  const PaymobSetupCard({super.key, required this.store});

  final AppsStore store;

  @override
  State<PaymobSetupCard> createState() => _PaymobSetupCardState();
}

class _PaymobSetupCardState extends State<PaymobSetupCard> {
  final _secret = TextEditingController();
  final _public = TextEditingController();
  final _integration = TextEditingController();
  final _hmac = TextEditingController();
  String _mode = 'test';
  PaymobSettings _saved = const PaymobSettings.empty();
  bool _loading = true;
  bool _saving = false;
  String? _message;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final saved = await widget.store.loadPaymob();
    if (!mounted) return;
    setState(() {
      _saved = saved;
      _mode = saved.mode ?? 'test';
      _loading = false;
    });
  }

  @override
  void dispose() {
    for (final c in [_secret, _public, _integration, _hmac]) {
      c.dispose();
    }
    super.dispose();
  }

  /// The four keys by the name the server uses, in the order the form shows
  /// them. Arabic on screen; the wire name stays Latin.
  static const Map<String, String> keyNames = {
    'secretKey': 'المفتاح السري',
    'publicKey': 'المفتاح العام',
    'integrationId': 'رقم التكامل',
    'hmacSecret': 'مفتاح التوقيع',
  };

  /// The platform's gateway state, from the server's own answer.
  static String serverLine(PaymobSettings s) {
    final server = s.server;
    if (server == null) {
      return 'حالة بوابة الدفع على السيرفر: مش معروفة دلوقتي';
    }
    if (!server.configured) {
      return 'السيرفر مش مربوط ببوابة دفع حقيقية'
          '${server.provider.isEmpty ? '' : ' (${server.provider})'}';
    }
    return 'السيرفر مربوط ببوابة الدفع — '
        '${server.isSandbox ? 'وضع تجريبي' : 'وضع حقيقي'}';
  }

  /// Which of the owner's keys are still missing. Missing keys mean "not saved
  /// from this screen yet", never "payment is down".
  static String keysLine(PaymobSettings s) {
    if (s.missingKeys.isEmpty) {
      final mode = s.mode == null
          ? ''
          : ' · الوضع ${s.mode == 'live' ? 'حقيقي' : 'تجريبي'}';
      return 'المفاتيح الأربعة محفوظة$mode';
    }
    final names = s.missingKeys.map((k) => keyNames[k] ?? k).join('، ');
    final ready = s.server?.configured == true;
    return 'ناقص: $names — '
        '${ready ? 'الدفع شغال على السيرفر، والمفاتيح دي بتخلي الفلوس توصل لك' : 'لسه متحفظوش'}';
  }

  /// A Paymob key must carry the mode it belongs to: a live key in test mode
  /// (or the other way round) is the mistake that wastes a day.
  static String? checkKey(String value, String prefix, String mode) {
    final v = value.trim();
    if (v.isEmpty) return null;
    if (!v.startsWith(prefix)) return 'المفتاح لازم يبدأ بـ $prefix';
    final live = v.startsWith('${prefix}live_');
    final test = v.startsWith('${prefix}test_');
    if (!live && !test) return 'المفتاح لازم يكون live أو test';
    if (live && mode == 'test') return 'ده مفتاح live والوضع test';
    if (test && mode == 'live') return 'ده مفتاح test والوضع live';
    return null;
  }

  static String? checkIntegration(String value) {
    final v = value.trim();
    if (v.isEmpty) return null;
    final parts = v.split(RegExp(r'[,\s]+')).where((p) => p.isNotEmpty);
    for (final p in parts) {
      if (!RegExp(r'^\d{3,}$').hasMatch(p)) {
        return 'رقم التكامل أرقام بس (زي 123456)';
      }
    }
    return null;
  }

  bool get _valid =>
      checkKey(_secret.text, 'sk_', _mode) == null &&
      checkKey(_public.text, 'pk_', _mode) == null &&
      checkIntegration(_integration.text) == null;

  bool get _changed =>
      _secret.text.trim().isNotEmpty ||
      _public.text.trim().isNotEmpty ||
      _integration.text.trim().isNotEmpty ||
      _hmac.text.trim().isNotEmpty ||
      _mode != (_saved.mode ?? 'test');

  bool get _canSave => !_saving && _valid && _changed;

  Future<void> _save() async {
    setState(() {
      _saving = true;
      _message = null;
      _error = null;
    });
    try {
      final saved = await widget.store.savePaymob(
        secretKey: _secret.text.trim().isEmpty ? null : _secret.text.trim(),
        publicKey: _public.text.trim().isEmpty ? null : _public.text.trim(),
        integrationId: _integration.text.trim().isEmpty
            ? null
            : _integration.text.trim(),
        hmacSecret: _hmac.text.trim().isEmpty ? null : _hmac.text.trim(),
        mode: _mode,
      );
      if (!mounted) return;
      setState(() {
        _saved = saved;
        _saving = false;
        _message = 'اتحفظت';
        for (final c in [_secret, _public, _integration, _hmac]) {
          c.clear();
        }
      });
    } on AppsFailure catch (e) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = e.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'مقدرتش أحفظ. جرّب تاني.';
      });
    }
  }

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('paymob.card'),
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      color: Pui.surface,
      borderRadius: BorderRadius.circular(2),
      border: Border.all(color: Pui.line),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'الدفع (Paymob)',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: Pui.ink,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'مفاتيح حساب Paymob بتاعك انت، عشان الفلوس تروح لك على طول. '
          'بتتحفظ على حسابك في المنصة، والسيرفر بيرجّع آخر ٤ أرقام بس. '
          'أي خانة تسيبها فاضية بتفضل زي ما هي محفوظة.',
          style: TextStyle(
            fontSize: 11.5,
            height: 1.6,
            fontWeight: FontWeight.w400,
            color: Pui.muted,
          ),
        ),
        const SizedBox(height: 10),
        if (_loading)
          Text(
            'بجيب المحفوظ…',
            key: const Key('paymob.loading'),
            style: TextStyle(fontSize: 12, color: Pui.muted),
          )
        else ...[
          // What the server says about taking money. It is the platform's
          // gateway, not the owner's keys: it can be ready while no key is
          // saved from this screen, so it never reads as "payment is off".
          Text(
            serverLine(_saved),
            key: const Key('paymob.server'),
            style: TextStyle(
              fontSize: 12,
              height: 1.6,
              color: _saved.server?.configured == true ? Pui.ink : Pui.muted,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            keysLine(_saved),
            key: const Key('paymob.state'),
            style: TextStyle(
              fontSize: 11.5,
              height: 1.6,
              fontWeight: FontWeight.w400,
              color: Pui.muted,
            ),
          ),
        ],
        const SizedBox(height: 12),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final m in const ['test', 'live'])
              // The same chip the dashboard bars use: the chosen one is
              // filled ink, the other is a 1px rule.
              Builder(
                builder: (_) => Material(
                  color: _mode == m ? Pui.ink : Colors.transparent,
                  child: InkWell(
                    key: Key('paymob.mode.$m'),
                    onTap: () => setState(() {
                      _mode = m;
                      _message = null;
                    }),
                    child: Container(
                      height: 32,
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: _mode == m ? Pui.ink : Pui.line,
                        ),
                      ),
                      child: Center(
                        widthFactor: 1,
                        child: Text(
                          m == 'test' ? 'تجريبي' : 'حقيقي',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w400,
                            color: _mode == m ? Colors.white : Pui.ink,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
          ),
        ),
        const SizedBox(height: 10),
        _field(
          'paymob.secret',
          'المفتاح السري (Secret Key)',
          _secret,
          'sk_test_… أو sk_live_…',
          _saved.secretKeyLast4,
          (v) => checkKey(v, 'sk_', _mode),
        ),
        _field(
          'paymob.public',
          'المفتاح العام (Public Key)',
          _public,
          'pk_test_… أو pk_live_…',
          _saved.publicKeyLast4,
          (v) => checkKey(v, 'pk_', _mode),
        ),
        _field(
          'paymob.integration',
          'رقم التكامل (Integration ID)',
          _integration,
          'رقم التكامل لكل وسيلة دفع، مفصول بفاصلة',
          _saved.integrationId,
          checkIntegration,
        ),
        _field(
          'paymob.hmac',
          'مفتاح التوقيع (HMAC Secret)',
          _hmac,
          'من لوحة Paymob',
          _saved.hmacSecretLast4,
          (_) => null,
        ),
        const SizedBox(height: 2),
        Text(
          'Webhook URL و Redirect URL بيتحطوا في صفحة الـ Integration ID على Paymob.',
          style: TextStyle(fontSize: 11, height: 1.6, color: Pui.muted),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton(
              key: const Key('paymob.save'),
              style: FilledButton.styleFrom(
                backgroundColor: Pui.ink,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Pui.line,
                disabledForegroundColor: Pui.muted,
                minimumSize: const Size(96, 40),
                padding: const EdgeInsets.symmetric(horizontal: 22),
                shape: const RoundedRectangleBorder(
                  borderRadius: BorderRadius.all(Radius.circular(2)),
                ),
                textStyle: const TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'IBMPlexSansArabic',
                ),
              ),
              onPressed: _canSave ? _save : null,
              child: Text(
                _saving ? 'بيتحفظ…' : 'احفظ',
                style: const TextStyle(fontSize: 12),
              ),
            ),
            if (_message != null)
              Text(
                _message!,
                key: const Key('paymob.saved'),
                style: TextStyle(fontSize: 12, color: Pui.ink),
              ),
            if (_error != null)
              Text(
                _error!,
                key: const Key('paymob.error'),
                style: TextStyle(
                  fontSize: 12,
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
          ],
        ),
      ],
    ),
  );

  Widget _field(
    String key,
    String label,
    TextEditingController controller,
    String hint,
    String? savedTail,
    String? Function(String) check,
  ) {
    final error = check(controller.text);
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            key: Key(key),
            controller: controller,
            obscureText: key == 'paymob.secret' || key == 'paymob.hmac',
            onChanged: (_) => setState(() {
              _message = null;
              _error = null;
            }),
            style: const TextStyle(fontSize: 12.5),
            decoration: InputDecoration(
              isDense: true,
              labelText: label,
              labelStyle: const TextStyle(fontSize: 12),
              hintText: savedTail == null ? hint : 'محفوظ: •••• $savedTail',
              hintStyle: TextStyle(fontSize: 11.5, color: Pui.muted),
              border: _fieldBorder,
              enabledBorder: _fieldBorder,
            ),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                error,
                key: Key('$key.error'),
                style: TextStyle(
                  fontSize: 11.5,
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
