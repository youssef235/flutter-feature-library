import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import 'soft_field.dart';

/// The client's own Paymob details, typed here and checked here. Nothing is
/// sent anywhere: saving needs a backend change the owner has not approved
/// yet, so the button stays off and the values live only in this screen's
/// fields (they are never logged, stored or put in a URL).
class PaymobSetupCard extends StatefulWidget {
  const PaymobSetupCard({super.key, this.onReady});

  /// Called with true when every required field passes its check. No value is
  /// passed out: the caller learns "ready", not the keys.
  final ValueChanged<bool>? onReady;

  @override
  State<PaymobSetupCard> createState() => _PaymobSetupCardState();
}

class _PaymobSetupCardState extends State<PaymobSetupCard> {
  final _secret = TextEditingController();
  final _public = TextEditingController();
  final _api = TextEditingController();
  final _integration = TextEditingController();
  final _hmac = TextEditingController();
  String _mode = 'test';

  @override
  void dispose() {
    for (final c in [_secret, _public, _api, _integration, _hmac]) {
      c.dispose();
    }
    super.dispose();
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

  bool get _ready =>
      _secret.text.trim().isNotEmpty &&
      _public.text.trim().isNotEmpty &&
      _api.text.trim().isNotEmpty &&
      _integration.text.trim().isNotEmpty &&
      checkKey(_secret.text, 'sk_', _mode) == null &&
      checkKey(_public.text, 'pk_', _mode) == null &&
      checkIntegration(_integration.text) == null;

  @override
  Widget build(BuildContext context) => Container(
    key: const Key('paymob.card'),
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
          'الدفع (Paymob)',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: Midnight.ink,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'بيانات حساب Paymob بتاعك انت، عشان الفلوس تروح لك على طول. '
          'لسه مش بتتحفظ: الحفظ محتاج موافقة على الباك إند.',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 11.5,
            height: 1.6,
            color: Midnight.muted,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 6,
          children: [
            for (final m in const ['test', 'live'])
              Builder(
                builder: (_) => ChoiceChip(
                  key: Key('paymob.mode.$m'),
                  label: Text(
                    m == 'test' ? 'تجريبي' : 'حقيقي',
                    style: const TextStyle(fontFamily: 'Cairo', fontSize: 12),
                  ),
                  selected: _mode == m,
                  side: _mode == m ? null : softFieldBorder.borderSide,
                  onSelected: (_) => setState(() => _mode = m),
                ),
              ),
          ],
        ),
        const SizedBox(height: 10),
        _field(
          'paymob.secret',
          'Secret Key',
          _secret,
          'sk_test_… أو sk_live_…',
          (v) => checkKey(v, 'sk_', _mode),
        ),
        _field(
          'paymob.public',
          'Public Key',
          _public,
          'pk_test_… أو pk_live_…',
          (v) => checkKey(v, 'pk_', _mode),
        ),
        _field(
          'paymob.api',
          'API Key',
          _api,
          'نفس المفتاح في الوضعين',
          (_) => null,
        ),
        _field(
          'paymob.integration',
          'Integration ID',
          _integration,
          'رقم التكامل لكل وسيلة دفع، مفصول بفاصلة',
          checkIntegration,
        ),
        _field('paymob.hmac', 'HMAC Secret', _hmac, 'من لوحة Paymob', (_) => null),
        const SizedBox(height: 4),
        Text(
          'Webhook URL و Redirect URL بيتحطوا في صفحة الـ Integration ID على Paymob، '
          'وهنعرضهم لك جاهزين للنسخ بعد ما الحفظ يتفتح.',
          style: TextStyle(
            fontFamily: 'Cairo',
            fontSize: 11,
            height: 1.6,
            color: Midnight.muted,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            FilledButton(
              key: const Key('paymob.save'),
              onPressed: null,
              child: const Text(
                'احفظ (مقفول لحد موافقة الباك إند)',
                style: TextStyle(fontFamily: 'Cairo', fontSize: 12),
              ),
            ),
            if (_ready)
              Text(
                'البيانات شكلها سليم',
                key: const Key('paymob.ready'),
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

  Widget _field(
    String key,
    String label,
    TextEditingController controller,
    String hint,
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
            onChanged: (_) {
              setState(() {});
              widget.onReady?.call(_ready);
            },
            style: const TextStyle(fontFamily: 'Cairo', fontSize: 12.5),
            decoration: InputDecoration(
              isDense: true,
              labelText: label,
              labelStyle: const TextStyle(fontFamily: 'Cairo', fontSize: 12),
              hintText: hint,
              hintStyle: TextStyle(
                fontFamily: 'Cairo',
                fontSize: 11.5,
                color: Midnight.muted,
              ),
              border: softFieldBorder,
              enabledBorder: softFieldBorder,
            ),
          ),
          if (error != null)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                error,
                key: Key('$key.error'),
                style: TextStyle(
                  fontFamily: 'Cairo',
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
