import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../apps_store.dart';
import '../ui/pui.dart';

/// The app's money and its language: which currency every price is written
/// in, and which script its numbers are written with.
///
/// Both are the app's own settings, saved the moment they are picked (the
/// same way the design section saves a colour), so the preview shows them at
/// once and the next build reads them. English needs the screens translated,
/// so it is shown as coming soon instead of switching an Arabic app into a
/// half-English one.
class MoneySection extends StatefulWidget {
  const MoneySection({super.key, required this.store, required this.app});

  final AppsStore store;
  final AppProject app;

  @override
  State<MoneySection> createState() => _MoneySectionState();
}

class _MoneySectionState extends State<MoneySection> {
  String _currency = AppCurrency.egp.code;
  String _language = AppLanguage.arabicEgypt.code;
  bool _saving = false;
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _read();
  }

  @override
  void didUpdateWidget(covariant MoneySection old) {
    super.didUpdateWidget(old);
    if (old.app.id != widget.app.id) _read();
  }

  void _read() {
    _currency = AppCurrency.byCode(
      widget.app.settings['currency'] as String?,
    ).code;
    _language = AppLanguage.byCode(
      widget.app.settings['language'] as String?,
    ).code;
  }

  /// Changing the currency does not convert anything: every price keeps the
  /// number the owner typed and only the symbol in front of it changes. That is
  /// surprising enough to say out loud before it happens, so the owner is not
  /// left thinking 100 became 100 riyals by itself.
  Future<bool> _confirmCurrency(String code) async {
    final currency = AppCurrency.byCode(code);
    final from = AppCurrency.byCode(_currency);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: Pui.surface,
          title: Text(
            'تغيير العملة',
            style: TextStyle(color: Pui.ink, fontSize: 16, fontWeight: FontWeight.w800),
          ),
          content: Text(
            'مفيش تحويل: السعر اللي هو ١٠٠ هيفضل ١٠٠، والرمز اللي جنبه هو اللي '
            'بيتغير (${from.symbol} ← ${currency.symbol}). '
            'لو الأرقام دي متسعّرة بالعملة القديمة، عدّلها بإيدك بعد التغيير.',
            key: const Key('money.currency.warning'),
            style: TextStyle(color: Pui.ink, fontSize: 13, height: 1.6),
          ),
          actions: [
            TextButton(
              key: const Key('money.currency.cancel'),
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text('إلغاء', style: TextStyle(color: Pui.muted, fontSize: 12.5)),
            ),
            TextButton(
              key: const Key('money.currency.confirm'),
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(
                'غيّر الرمز',
                style: TextStyle(color: Pui.primary, fontSize: 12.5, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
    return ok ?? false;
  }

  Future<void> _save({String? currency, String? language}) async {
    if (currency != null && currency != _currency) {
      final go = await _confirmCurrency(currency);
      if (!mounted || !go) return;
    }
    setState(() {
      _saving = true;
      _saved = false;
      if (currency != null) _currency = currency;
      if (language != null) _language = language;
    });
    try {
      await widget.store.setMoney(
        widget.app.id,
        currency: currency,
        language: language,
      );
      if (!mounted) return;
      setState(() {
        _saving = false;
        _saved = true;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('مقدرناش نحفظ الإعداد، جرّب تاني.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return PuiCard(
      radius: 18,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'العملة واللغة',
                  style: TextStyle(
                    color: Pui.ink,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (_saving)
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              else if (_saved)
                Text(
                  'اتحفظ',
                  key: const Key('money.saved'),
                  style: TextStyle(color: Pui.muted, fontSize: 11.5),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'كل سعر وكل رقم في التطبيق بيتكتب بالعملة دي. الاختيار بيوصل للبناء الجاي.',
            style: TextStyle(color: Pui.muted, fontSize: 12, height: 1.5),
          ),
          const SizedBox(height: 14),
          Text(
            'العملة',
            style: TextStyle(color: Pui.ink, fontSize: 12, height: 1.4),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final currency in AppCurrency.all)
                _chip(
                  key: Key('money.currency.${currency.code}'),
                  label: '${currency.symbol}  ${currency.code}',
                  on: _currency == currency.code,
                  onTap: () => _save(currency: currency.code),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            'لغة التطبيق',
            style: TextStyle(color: Pui.ink, fontSize: 12, height: 1.4),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final language in AppLanguage.values)
                if (language == AppLanguage.english)
                  _chip(
                    key: const Key('money.language.en'),
                    label: 'English · قريبًا',
                    on: false,
                    onTap: null,
                  )
                else
                  _chip(
                    key: Key('money.language.${language.code}'),
                    label: language.label,
                    on: _language == language.code,
                    onTap: () => _save(language: language.code),
                  ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'اللغة بتحدد اتجاه التطبيق ونظام أرقامه. الإنجليزي محتاج ترجمة كل الشاشات، فبيظهر لما تخلص.',
            style: TextStyle(color: Pui.muted, fontSize: 11.5, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _chip({
    required Key key,
    required String label,
    required bool on,
    required VoidCallback? onTap,
  }) {
    final enabled = onTap != null;
    return InkWell(
      key: key,
      onTap: onTap,
      borderRadius: BorderRadius.circular(99),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: on ? Pui.accentSoft : Pui.surface2,
          borderRadius: BorderRadius.circular(99),
          border: Border.all(color: on ? Pui.primary : Pui.line),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: !enabled
                ? Pui.muted
                : (on ? Pui.primary : Pui.ink),
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
