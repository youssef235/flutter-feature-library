import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../addresses_config.dart';
import '../../domain/entities/saved_address.dart';
import '../cubit/addresses_cubit.dart';

/// The saved-addresses screen (design restaurant/ro1: العناوين
/// المحفوظة): one card per address with label, default badge and
/// تعديل/حذف, plus "+ إضافة عنوان جديد" at the bottom. Arabic-first RTL,
/// pure UI (rule 12).
class AddressesScreen extends StatelessWidget {
  const AddressesScreen({super.key, required this.config});

  final AddressesConfig config;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar:
            AppBar(title: const Text('العناوين المحفوظة'), centerTitle: true),
        body: SafeArea(
          child: BlocBuilder<AddressesCubit, AddressesState>(
            builder: (context, state) {
              if (state.status == AddressesStatus.loading) {
                return const Center(child: CircularProgressIndicator());
              }
              final cubit = context.read<AddressesCubit>();
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (state.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 32),
                      child: Center(child: Text('لسه مفيش عناوين محفوظة')),
                    ),
                  for (final address in state.addresses)
                    _AddressCard(
                      address: address,
                      onEdit: () => showDialog<void>(
                        context: context,
                        builder: (_) => BlocProvider.value(
                          value: cubit,
                          child: _AddressFormDialog(address: address),
                        ),
                      ),
                      onDelete: () => showDialog<void>(
                        context: context,
                        builder: (_) => BlocProvider.value(
                          value: cubit,
                          child: _DeleteAddressDialog(address: address),
                        ),
                      ),
                      onMakeDefault: () => cubit.makeDefault(address.id),
                    ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    key: const Key('addresses.add'),
                    onPressed: () => showDialog<void>(
                      context: context,
                      builder: (_) => BlocProvider.value(
                        value: cubit,
                        child: const _AddressFormDialog(),
                      ),
                    ),
                    icon: const Icon(Icons.add),
                    label: const Text('إضافة عنوان جديد'),
                  ),
                  if (state.status == AddressesStatus.failure &&
                      state.errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(state.errorMessage!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.error)),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _AddressCard extends StatelessWidget {
  const _AddressCard({
    required this.address,
    required this.onEdit,
    required this.onDelete,
    required this.onMakeDefault,
  });

  final SavedAddress address;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onMakeDefault;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                    child: Text(address.label,
                        style: theme.textTheme.titleMedium)),
                if (address.isDefault)
                  Container(
                    key: Key('addresses.default.${address.id}'),
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text('الافتراضي',
                        style: theme.textTheme.labelSmall),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(address.details, style: theme.textTheme.bodySmall),
            if (address.phone != null)
              Text('موبايل: ${address.phone}',
                  style: theme.textTheme.bodySmall),
            if (address.note != null)
              Text(address.note!,
                  style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            Row(
              children: [
                TextButton(
                    key: Key('addresses.edit.${address.id}'),
                    onPressed: onEdit,
                    child: const Text('تعديل')),
                TextButton(
                    key: Key('addresses.delete.${address.id}'),
                    onPressed: onDelete,
                    child: const Text('حذف')),
                const Spacer(),
                if (!address.isDefault)
                  TextButton(
                      key: Key('addresses.makeDefault.${address.id}'),
                      onPressed: onMakeDefault,
                      child: const Text('تعيين كافتراضي')),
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
  const _AddressFormDialog({this.address});

  final SavedAddress? address;

  @override
  State<_AddressFormDialog> createState() => _AddressFormDialogState();
}

class _AddressFormDialogState extends State<_AddressFormDialog> {
  late final TextEditingController _label =
      TextEditingController(text: widget.address?.label ?? '');
  late final TextEditingController _details =
      TextEditingController(text: widget.address?.details ?? '');
  bool _busy = false;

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
        ? await cubit.add(_label.text.trim(), _details.text.trim())
        : await cubit.edit(
            existing.id, _label.text.trim(), _details.text.trim());
    if (!mounted) return;
    if (ok) Navigator.of(context).pop();
    setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.address != null;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: Text(editing ? 'تعديل العنوان' : 'إضافة عنوان جديد'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              key: const Key('addresses.label'),
              controller: _label,
              decoration: const InputDecoration(labelText: 'اسم العنوان'),
              onChanged: (_) => setState(() {}),
            ),
            TextField(
              key: const Key('addresses.details'),
              controller: _details,
              decoration:
                  const InputDecoration(labelText: 'العنوان بالتفصيل'),
              onChanged: (_) => setState(() {}),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إلغاء')),
          FilledButton(
            key: const Key('addresses.save'),
            onPressed: _busy || !_valid ? null : _save,
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }
}

class _DeleteAddressDialog extends StatelessWidget {
  const _DeleteAddressDialog({required this.address});

  final SavedAddress address;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: const Text('حذف العنوان'),
        content: Text('متأكد إنك عايز تحذف "${address.label}"؟'),
        actions: [
          TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إلغاء')),
          FilledButton(
            key: const Key('addresses.confirmDelete'),
            onPressed: () {
              context.read<AddressesCubit>().remove(address.id);
              Navigator.of(context).pop();
            },
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }
}
