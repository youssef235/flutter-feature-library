import 'package:app_core/app_core.dart';

import 'package:material_ui/material_ui.dart';

import '../../apps_store.dart';
import '../../owner_admin_api.dart';
import '../pui.dart';
import 'owner_pages.dart' show OwnerRow, OwnerTable, ownerCell;
import 'shell.dart';
import 'store_pages.dart';

/// مدن التوصيل: the cities the owner delivers to and what delivery costs in
/// each one. The list and its order are the server's; a city is added here,
/// edited in place, and removed behind a confirm because orders already placed
/// keep the name and the price they were charged.
class DashStoreShippingCitiesPage extends StatefulWidget {
  const DashStoreShippingCitiesPage({
    super.key,
    required this.t,
    required this.app,
    required this.store,
    this.api,
  });

  final Dash t;
  final AppProject app;
  final AppsStore store;

  /// A test's fake; a real build reads the app's own connection.
  final OwnerAdminApi? api;

  @override
  State<DashStoreShippingCitiesPage> createState() =>
      _DashStoreShippingCitiesPageState();
}

class _DashStoreShippingCitiesPageState
    extends State<DashStoreShippingCitiesPage> {
  final TextEditingController _name = TextEditingController();
  final TextEditingController _price = TextEditingController();

  List<ShippingCity> _cities = const [];
  bool _loading = true;
  bool _saving = false;
  String? _error;

  /// The city whose row is mid-delete; its row takes no second press.
  String? _removing;

  OwnerAdminApi? get _api => widget.api ?? ownerApiOf(widget.store);

  @override
  void initState() {
    super.initState();
    _name.addListener(() => setState(() {}));
    _price.addListener(() => setState(() {}));
    _load();
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final api = _api;
    if (api == null) {
      setState(() {
        _loading = false;
        _error = 'لا يوجد اتصال بالسيرفر من هذه الشاشة.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final cities = await api.shippingCities(widget.app.id);
      if (!mounted) return;
      setState(() {
        _cities = cities;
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

  /// The price as a number, or null while the box holds something that is not
  /// a price yet. A negative number is not a price either.
  num? get _typedPrice {
    final raw = _price.text.trim();
    if (raw.isEmpty) return null;
    final value = num.tryParse(raw);
    if (value == null || value < 0) return null;
    return value;
  }

  bool get _canAdd =>
      !_saving && _name.text.trim().isNotEmpty && _typedPrice != null;

  Future<void> _add() async {
    final api = _api;
    final price = _typedPrice;
    if (api == null || _saving) return;
    final name = _name.text.trim();
    if (name.isEmpty || price == null) return;
    setState(() => _saving = true);
    try {
      await api.createShippingCity(widget.app.id, name: name, price: price);
      if (!mounted) return;
      _name.clear();
      _price.clear();
      setState(() => _saving = false);
      storeSnack(context, 'المدينة «$name» اتضافت.', ok: true);
      await _load();
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      storeSnack(context, storeErrorMessage(e));
    }
  }

  Future<void> _edit(ShippingCity city) async {
    final api = _api;
    if (api == null) return;
    final answer = await _editDialog(city);
    if (answer == null || !mounted) return;
    final (name, price) = answer;
    if (name == city.name && price == city.price) return;
    setState(() => _saving = true);
    try {
      await api.updateShippingCity(
        widget.app.id,
        city.id,
        name: name == city.name ? null : name,
        price: price == city.price ? null : price,
      );
      if (!mounted) return;
      setState(() => _saving = false);
      storeSnack(context, 'المدينة «$name» اتعدّلت.', ok: true);
      await _load();
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      storeSnack(context, storeErrorMessage(e));
    }
  }

  Future<(String, num)?> _editDialog(ShippingCity city) =>
      showDialog<(String, num)>(
        context: context,
        builder: (_) => _CityEditDialog(t: widget.t, city: city),
      );

  Future<void> _remove(ShippingCity city) async {
    final api = _api;
    if (api == null || _removing != null) return;
    final go = await storeConfirm(
      context,
      title:
          'حذف مدينة «${city.name}»؟ سيتوقف التوصيل إليها، والطلبات التي '
          'أُنشئت قبل ذلك لا تتأثر.',
      confirm: 'احذف المدينة',
    );
    if (go != true || !mounted) return;
    setState(() => _removing = city.id);
    try {
      await api.deleteShippingCity(widget.app.id, city.id);
      if (!mounted) return;
      setState(() => _removing = null);
      storeSnack(context, 'المدينة «${city.name}» اتشالت.', ok: true);
      await _load();
    } catch (e) {
      if (!mounted) return;
      setState(() => _removing = null);
      storeSnack(context, storeErrorMessage(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    if (_loading) return const Center(child: CircularProgressIndicator());
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('مدن التوصيل', style: t.a(19, FontWeight.w700)),
        const SizedBox(height: 6),
        Text(
          'المدينة وسعر التوصيل فيها. العميل بيختار مدينته وقت الطلب، '
          'والسعر المذكور هنا هو الذي يُحتسب.',
          style: t.p(11.5, FontWeight.w500, t.muted),
        ),
        const SizedBox(height: 16),
        if (_error != null) ...[
          StoreMessage(
            t: t,
            text: _error!,
            action: 'جرّب مجددًا',
            onAction: _load,
          ),
          const SizedBox(height: 16),
        ],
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
              Text('ضيف مدينة', style: t.a(15)),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    flex: 3,
                    child: _CityField(
                      t: t,
                      label: 'اسم المدينة',
                      controller: _name,
                      hint: 'الجيزة',
                      enabled: !_saving,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: _CityField(
                      t: t,
                      label: 'سعر التوصيل (${AppMoney.currency.symbol})',
                      controller: _price,
                      hint: '30',
                      numeric: true,
                      enabled: !_saving,
                    ),
                  ),
                  const SizedBox(width: 12),
                  PuiButton(
                    label: 'أضف المدينة',
                    onPressed: _canAdd ? _add : null,
                    loading: _saving,
                  ),
                ],
              ),
              if (_price.text.trim().isNotEmpty && _typedPrice == null) ...[
                const SizedBox(height: 8),
                Text(
                  'السعر لازم يكون رقم صفر أو أكبر.',
                  style: t.p(11, FontWeight.w400, const Color(0xFF8C1D18)),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (_cities.isEmpty)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: t.panel,
              border: Border.all(color: t.line),
              borderRadius: BorderRadius.circular(2),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'لا توجد مدن توصيل بعد.',
                  style: t.p(12.5, FontWeight.w600, t.ink),
                ),
                const SizedBox(height: 6),
                Text(
                  'التوصيل لا يعمل حتى تضيف مدينة واحدة على الأقل. '
                  'الاستلام من الفرع شغال من غير مدن.',
                  style: t.p(11.5, FontWeight.w400, t.muted),
                ),
              ],
            ),
          )
        else
          OwnerTable(
            t: t,
            headers: const [(3, 'المدينة'), (2, 'سعر التوصيل'), (2, 'إجراء')],
            rows: [
              for (final city in _cities)
                OwnerRow(
                  t: t,
                  cells: [
                    ownerCell(t, city.name, flex: 3, strong: true),
                    ownerCell(t, '${dashDigits(city.priceLabel)} ج', flex: 2),
                    (
                      2,
                      Row(
                        children: [
                          TextButton(
                            key: Key('shipping.edit.${city.id}'),
                            onPressed: _saving ? null : () => _edit(city),
                            child: Text('تعديل', style: t.p(12)),
                          ),
                          const SizedBox(width: 4),
                          if (_removing == city.id)
                            const SizedBox(
                              width: 14,
                              height: 14,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          else
                            TextButton(
                              key: Key('shipping.delete.${city.id}'),
                              onPressed: _removing == null
                                  ? () => _remove(city)
                                  : null,
                              child: Text(
                                'حذف',
                                style: t.p(
                                  12,
                                  FontWeight.w400,
                                  const Color(0xFF8C1D18),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
            ],
          ),
      ],
    );
  }
}

/// تعديل مدينة: the name and the price in their own boxes, and its own state so
/// the controllers live exactly as long as the dialog does.
class _CityEditDialog extends StatefulWidget {
  const _CityEditDialog({required this.t, required this.city});

  final Dash t;
  final ShippingCity city;

  @override
  State<_CityEditDialog> createState() => _CityEditDialogState();
}

class _CityEditDialogState extends State<_CityEditDialog> {
  late final TextEditingController _name = TextEditingController(
    text: widget.city.name,
  );
  late final TextEditingController _price = TextEditingController(
    text: widget.city.price.toStringAsFixed(2),
  );

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    super.dispose();
  }

  num? get _typedPrice {
    final value = num.tryParse(_price.text.trim());
    if (value == null || value < 0) return null;
    return value;
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.t;
    final name = _name.text.trim();
    final price = _typedPrice;
    final ok = name.isNotEmpty && price != null;
    return AlertDialog(
      title: Text('تعديل مدينة ${widget.city.name}', style: t.p(14)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _CityField(
            t: t,
            label: 'اسم المدينة',
            controller: _name,
            hint: 'الجيزة',
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          _CityField(
            t: t,
            label: 'سعر التوصيل (${AppMoney.currency.symbol})',
            controller: _price,
            hint: '30',
            numeric: true,
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text('رجوع', style: t.p(12.5)),
        ),
        FilledButton(
          onPressed: ok ? () => Navigator.of(context).pop((name, price)) : null,
          child: Text('احفظ', style: t.p(12.5)),
        ),
      ],
    );
  }
}

/// One labelled box: the city's name, or its price.
class _CityField extends StatelessWidget {
  const _CityField({
    required this.t,
    required this.label,
    required this.controller,
    required this.hint,
    this.numeric = false,
    this.enabled = true,
    this.onChanged,
  });

  final Dash t;
  final String label;
  final TextEditingController controller;
  final String hint;
  final bool numeric;
  final bool enabled;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(label, style: t.p(11.5, FontWeight.w600, t.ink)),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: t.field,
            border: Border.all(color: t.line),
            borderRadius: BorderRadius.circular(2),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
          // The label above is drawn text: without this the field reached the
          // tree named by its own value («30», «الجيزة»), so a screen reader
          // could not say which box it was in (measured on the live dashboard).
          child: Semantics(
            label: label,
            child: TextField(
              controller: controller,
              enabled: enabled,
              keyboardType: numeric
                  ? const TextInputType.numberWithOptions(decimal: true)
                  : TextInputType.text,
              autocorrect: false,
              onChanged: onChanged,
              style: t.p(12.5, FontWeight.w400, t.ink),
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                hintText: hint,
                hintStyle: t.p(12, FontWeight.w400, t.muted),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
