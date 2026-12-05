import 'package:material_ui/material_ui.dart';

import '../domain/entities/admin_collection.dart'
    show AdminImagePicker;
import 'store_admin.dart';
import 'store_admin_cubit.dart';
import 'store_admin_image_field.dart';

Future<bool> confirmAdmin(BuildContext context, String text) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        content: Text(text),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    ),
  );
  return ok ?? false;
}

Future<void> showCategoryDialog(
  BuildContext context,
  StoreAdminCubit cubit, {
  StoreAdminCategory? existing,
  AdminImagePicker? picker,
}) async {
  final name = TextEditingController(text: existing?.name);
  final sub = TextEditingController(text: existing?.subtitle);
  final img = TextEditingController(text: existing?.imageUrl);
  await showDialog<void>(
    context: context,
    builder: (c) => Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        title: Text(existing == null ? 'قسم جديد' : 'تعديل القسم'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const Key('cat-name'),
                controller: name,
                decoration: const InputDecoration(labelText: 'الاسم'),
              ),
              TextField(
                key: const Key('cat-subtitle'),
                controller: sub,
                decoration: const InputDecoration(labelText: 'وصف قصير'),
              ),
              StoreImageField(
                fieldKey: const Key('cat-image'),
                controller: img,
                picker: picker,
                cubit: cubit,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('إلغاء'),
          ),
          _SaveButton(
            key: const Key('save-category'),
            onSave: () async {
              final ok = await cubit.saveCategory(
                StoreAdminCategoryInput(
                  name: name.text,
                  subtitle: sub.text,
                  position: existing?.position,
                  iconKey: existing?.iconKey,
                  imageUrl: img.text.trim().isEmpty ? null : img.text.trim(),
                ),
                id: existing?.id,
              );
              if (ok && c.mounted) Navigator.pop(c);
            },
          ),
        ],
      ),
    ),
  );
}

/// The dialogs' save button: shows "بيتحفظ…" and ignores presses until the
/// save answers, so a slow server cannot get the same item twice.
class _SaveButton extends StatefulWidget {
  const _SaveButton({super.key, required this.onSave});
  final Future<void> Function() onSave;

  @override
  State<_SaveButton> createState() => _SaveButtonState();
}

class _SaveButtonState extends State<_SaveButton> {
  bool _saving = false;

  Future<void> _press() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await widget.onSave();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) => FilledButton(
    onPressed: _saving ? null : _press,
    child: Text(_saving ? 'بيتحفظ…' : 'حفظ'),
  );
}

List<String> _split(String s) => [
  for (final e in s.split(','))
    if (e.trim().isNotEmpty) e.trim(),
];

Future<void> showProductDialog(
  BuildContext context,
  StoreAdminCubit cubit,
  List<StoreAdminCategory> cats, {
  StoreAdminProduct? existing,
  AdminImagePicker? picker,
}) async {
  final name = TextEditingController(text: existing?.name);
  final brand = TextEditingController(text: existing?.brand);
  final desc = TextEditingController(text: existing?.description);
  final price = TextEditingController(
    text: existing == null ? '' : '${existing.price}',
  );
  final old = TextEditingController(
    text: existing?.oldPrice == null ? '' : '${existing!.oldPrice}',
  );
  final sizes = TextEditingController(text: existing?.sizes.join(', '));
  final colors = TextEditingController(text: existing?.colors.join(', '));
  final img = TextEditingController(text: existing?.imageUrl);
  var catId = existing?.categoryId ?? cats.first.id;
  var isNew = existing?.isNew ?? false;
  await showDialog<void>(
    context: context,
    builder: (c) => Directionality(
      textDirection: TextDirection.rtl,
      child: StatefulBuilder(
        builder: (c, set) => AlertDialog(
          title: Text(existing == null ? 'منتج جديد' : 'تعديل المنتج'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  key: const Key('prod-category'),
                  initialValue: cats.any((e) => e.id == catId)
                      ? catId
                      : cats.first.id,
                  items: [
                    for (final k in cats)
                      DropdownMenuItem(value: k.id, child: Text(k.name)),
                  ],
                  onChanged: (v) => set(() => catId = v ?? catId),
                  decoration: const InputDecoration(labelText: 'القسم'),
                ),
                TextField(
                  key: const Key('prod-name'),
                  controller: name,
                  decoration: const InputDecoration(labelText: 'الاسم'),
                ),
                TextField(
                  key: const Key('prod-brand'),
                  controller: brand,
                  decoration: const InputDecoration(labelText: 'العلامة'),
                ),
                TextField(
                  key: const Key('prod-desc'),
                  controller: desc,
                  decoration: const InputDecoration(labelText: 'الوصف'),
                ),
                TextField(
                  key: const Key('prod-price'),
                  controller: price,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'السعر'),
                ),
                TextField(
                  key: const Key('prod-old-price'),
                  controller: old,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'السعر قبل الخصم (اختياري)',
                  ),
                ),
                TextField(
                  key: const Key('prod-sizes'),
                  controller: sizes,
                  decoration: const InputDecoration(
                    labelText: 'المقاسات (مفصولة بفاصلة)',
                  ),
                ),
                TextField(
                  key: const Key('prod-colors'),
                  controller: colors,
                  decoration: const InputDecoration(
                    labelText: 'الألوان (مفصولة بفاصلة)',
                  ),
                ),
                StoreImageField(
                  fieldKey: const Key('prod-image'),
                  controller: img,
                  picker: picker,
                  cubit: cubit,
                ),
                SwitchListTile(
                  key: const Key('prod-new'),
                  value: isNew,
                  onChanged: (v) => set(() => isNew = v),
                  title: const Text('جديد'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: const Text('إلغاء'),
            ),
            _SaveButton(
              key: const Key('save-product'),
              onSave: () async {
                final ok = await cubit.saveProduct(
                  StoreAdminProductInput(
                    categoryId: catId,
                    name: name.text,
                    brand: brand.text,
                    description: desc.text,
                    price: double.tryParse(price.text.trim()) ?? 0,
                    oldPrice: double.tryParse(old.text.trim()),
                    isNew: isNew,
                    sizes: _split(sizes.text),
                    colors: _split(colors.text),
                    imageUrl: img.text.trim().isEmpty ? null : img.text.trim(),
                  ),
                  id: existing?.id,
                );
                if (ok && c.mounted) Navigator.pop(c);
              },
            ),
          ],
        ),
      ),
    ),
  );
}
