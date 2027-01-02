import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../addresses_config.dart';
import '../../domain/entities/address_city.dart';
import '../../domain/entities/saved_address.dart';
import '../../addresses_strings.dart';
import '../cubit/addresses_cubit.dart';

/// The saved-addresses screen (design restaurant/ro1: العناوين
/// المحفوظة, store/s8: عناوين الشحن): one card per address with label,
/// default badge and تعديل/حذف, plus "+ إضافة عنوان جديد" at the bottom.
/// The host picks the [tint] and [title] per template (amber for the
/// restaurant, violet for the store). Arabic-first RTL, pure UI (rule 12).
class AddressesScreen extends StatelessWidget {
  const AddressesScreen({
    super.key,
    required this.config,
    this.tint = MidnightTint.amberBase,
    this.title,
    this.strings,
  });

  /// Null reads the app's own language at build time.
  final AddressesStrings? strings;

  final AddressesConfig config;
  final MidnightTint tint;

  /// Null reads the app's own language.
  final String? title;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? AddressesStrings.forAppLanguage;
    return BlocBuilder<AddressesCubit, AddressesState>(
      builder: (context, state) {
        final cubit = context.read<AddressesCubit>();
        Widget body;
        if (state.status == AddressesStatus.loading) {
          body = const Center(child: CircularProgressIndicator());
        } else {
          body = ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              if (state.isEmpty)
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 32),
                  child: Center(
                    child: Text(
                      s.empty,
                      style: TextStyle(color: Midnight.muted),
                    ),
                  ),
                ),
              for (final address in state.addresses)
                _AddressCard(
                  s: s,
                  address: address,
                  tint: tint,
                  onEdit: () => showDialog<void>(
                    context: context,
                    builder: (_) => BlocProvider.value(
                      value: cubit,
                      child: _AddressFormDialog(address: address, s: s),
                    ),
                  ),
                  onDelete: () => showDialog<void>(
                    context: context,
                    builder: (_) => BlocProvider.value(
                      value: cubit,
                      child: _DeleteAddressDialog(address: address, s: s),
                    ),
                  ),
                  onMakeDefault: () => cubit.makeDefault(address.id),
                ),
              if (state.status == AddressesStatus.failure &&
                  state.errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    state.errorMessage!,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Midnight.danger),
                  ),
                ),
            ],
          );
        }
        return MidnightScaffold(
          tint: tint,
          bottom: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
            child: KeyedSubtree(
              key: const Key('addresses.add'),
              child: Material(
                color: Midnight.action,
                borderRadius: BorderRadius.circular(2),
                child: InkWell(
                  borderRadius: BorderRadius.circular(2),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (_) => BlocProvider.value(
                      value: cubit,
                      child: _AddressFormDialog(s: s),
                    ),
                  ),
                  child: Container(
                    height: 50,
                    alignment: Alignment.center,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add, size: 18, color: Midnight.bg),
                        const SizedBox(width: 8),
                        Text(
                          s.addNew,
                          style: MidnightType.bodyStrong.copyWith(
                            color: Midnight.bg,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          child: Column(
            children: [
              MidnightAppBar(title: title ?? s.savedTitle),
              Expanded(child: body),
            ],
          ),
        );
      },
    );
  }
}

/// The glyph an address label stands for, in either language: an English
/// address saved as «Home» used to get the generic pin.
IconData addressLabelIcon(String label) {
  if (saysWord(label, ['منزل', 'home', 'house'])) return Icons.home_outlined;
  if (saysWord(label, ['شغل', 'عمل', 'work', 'office'])) {
    return Icons.work_outline;
  }
  return Icons.location_on_outlined;
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({
    this.s,
    required this.address,
    required this.tint,
    required this.onEdit,
    required this.onDelete,
    required this.onMakeDefault,
  });

  /// Null reads the app's own language.
  final AddressesStrings? s;

  final SavedAddress address;
  final MidnightTint tint;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onMakeDefault;

  IconData get _icon => addressLabelIcon(address.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        radius: 18,
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(2),
                border: Border.all(color: Midnight.line),
              ),
              child: Icon(_icon, size: 19, color: Midnight.action),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        AppMoney.serverText(address.label),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Midnight.ink,
                        ),
                      ),
                      if (address.isDefault) ...[
                        const SizedBox(width: 8),
                        Container(
                          key: Key('addresses.default.${address.id}'),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Midnight.action,
                            borderRadius: BorderRadius.circular(2),
                          ),
                          child: Text(
                            (s ?? AddressesStrings.forAppLanguage).defaultBadge,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Midnight.bg,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    address.details,
                    style: TextStyle(
                      fontSize: 11,
                      height: 1.6,
                      color: Midnight.muted,
                    ),
                  ),
                  if (address.phone != null)
                    Text(
                      (s ?? AddressesStrings.forAppLanguage).phone(
                        address.phone!,
                      ),
                      style: TextStyle(fontSize: 11, color: Midnight.muted),
                    ),
                  if (address.note != null)
                    Text(
                      address.note!,
                      style: TextStyle(fontSize: 11, color: Midnight.muted),
                    ),
                  if (!address.isDefault)
                    GestureDetector(
                      key: Key('addresses.makeDefault.${address.id}'),
                      onTap: onMakeDefault,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          (s ?? AddressesStrings.forAppLanguage).makeDefault,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Midnight.action,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GestureDetector(
                  key: Key('addresses.edit.${address.id}'),
                  onTap: onEdit,
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      (s ?? AddressesStrings.forAppLanguage).edit,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: Midnight.muted,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                GestureDetector(
                  key: Key('addresses.delete.${address.id}'),
                  onTap: onDelete,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Text(
                      (s ?? AddressesStrings.forAppLanguage).delete,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: Midnight.danger,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Add/edit form: label + details, matching the design's edit flow.
class _AddressFormDialog extends StatefulWidget {
  const _AddressFormDialog({this.address, this.s});

  /// Null reads the app's own language.
  final AddressesStrings? s;

  final SavedAddress? address;

  @override
  State<_AddressFormDialog> createState() => _AddressFormDialogState();
}

class _AddressFormDialogState extends State<_AddressFormDialog> {
  late final TextEditingController _label = TextEditingController(
    text: widget.address?.label ?? '',
  );
  late final TextEditingController _details = TextEditingController(
    text: widget.address?.details ?? '',
  );
  bool _busy = false;
  String? _error;
  List<AddressCity> _cities = const [];
  AddressCity? _city;

  @override
  void initState() {
    super.initState();
    _loadCities();
  }

  /// The owner prices delivery per city, so the address carries one.
  Future<void> _loadCities() async {
    try {
      final cities = await context.read<AddressesCubit>().loadCities();
      if (!mounted) return;
      setState(() {
        _cities = cities;
        if (_city == null && widget.address?.cityId != null) {
          for (final c in cities) {
            if (c.id == widget.address!.cityId) _city = c;
          }
        }
      });
    } catch (_) {
      // No cities is a valid state: the address saves without one.
    }
  }

  bool get _valid =>
      _label.text.trim().isNotEmpty && _details.text.trim().isNotEmpty;

  @override
  void dispose() {
    _label.dispose();
    _details.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final cubit = context.read<AddressesCubit>();
    final existing = widget.address;
    final ok = existing == null
        ? await cubit.add(
            _label.text.trim(),
            _details.text.trim(),
            cityId: _city?.id,
          )
        : await cubit.edit(
            existing.id,
            _label.text.trim(),
            _details.text.trim(),
            cityId: _city?.id,
          );
    if (!mounted) return;
    if (ok) {
      Navigator.of(context).pop();
    }
    setState(() {
      _busy = false;
      _error = ok
          ? null
          : (widget.s ?? AddressesStrings.forAppLanguage).saveFailed;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.s ?? AddressesStrings.forAppLanguage;
    final editing = widget.address != null;
    return Directionality(
      textDirection: AppMoney.language.isArabic
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: AlertDialog(
        title: Text(editing ? s.editTitle : s.addNew),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_cities.isNotEmpty)
              DropdownButtonFormField<AddressCity>(
                key: const Key('addresses.city'),
                initialValue: _city,
                // A city name plus its delivery price is wider than a phone
                // dialog; let the row shrink instead of overflowing.
                isExpanded: true,
                decoration: InputDecoration(labelText: s.city),
                items: [
                  for (final c in _cities)
                    DropdownMenuItem(
                      value: c,
                      child: Text('${c.name} — ${AppMoney.price(c.price)}'),
                    ),
                ],
                onChanged: (c) => setState(() => _city = c),
              ),
            TextField(
              key: const Key('addresses.label'),
              controller: _label,
              decoration: InputDecoration(labelText: s.labelField),
              onChanged: (_) => setState(() {}),
            ),
            TextField(
              key: const Key('addresses.details'),
              controller: _details,
              decoration: InputDecoration(labelText: s.detailsField),
              onChanged: (_) => setState(() {}),
            ),
            if (!_valid)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  s.fillHint,
                  key: const Key('addresses.hint'),
                  style: TextStyle(fontSize: 12, color: Midnight.muted),
                ),
              ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  _error!,
                  key: const Key('addresses.error'),
                  style: TextStyle(fontSize: 12, color: Midnight.danger),
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.cancel),
          ),
          FilledButton(
            key: const Key('addresses.save'),
            onPressed: _busy || !_valid ? null : _save,
            child: Text(s.save),
          ),
        ],
      ),
    );
  }
}

class _DeleteAddressDialog extends StatelessWidget {
  const _DeleteAddressDialog({required this.address, this.s});

  final SavedAddress address;

  /// Null reads the app's own language.
  final AddressesStrings? s;

  @override
  Widget build(BuildContext context) {
    final s = this.s ?? AddressesStrings.forAppLanguage;
    return Directionality(
      textDirection: AppMoney.language.isArabic
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: AlertDialog(
        title: Text(s.deleteTitle),
        content: Text(s.deleteBody(address.label)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(s.cancel),
          ),
          FilledButton(
            key: const Key('addresses.confirmDelete'),
            onPressed: () {
              context.read<AddressesCubit>().remove(address.id);
              Navigator.of(context).pop();
            },
            child: Text(s.delete),
          ),
        ],
      ),
    );
  }
}
