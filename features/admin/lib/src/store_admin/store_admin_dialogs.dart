import 'package:material_ui/material_ui.dart';

import '../domain/entities/admin_collection.dart' show AdminImagePicker;
import 'store_admin.dart';
import 'store_admin_cubit.dart';
import 'store_admin_image_field.dart';
import 'store_admin_strings.dart';

Future<bool> confirmAdmin(BuildContext context, String text) async {
  final s = StoreAdminStrings.forAppLanguage;
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => Directionality(
      textDirection: s.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: AlertDialog(
        content: Text(text),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(s.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(s.delete),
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
  final s = StoreAdminStrings.forAppLanguage;
  final name = TextEditingController(text: existing?.name);
  final sub = TextEditingController(text: existing?.subtitle);
  final img = TextEditingController(text: existing?.imageUrl);
  await showDialog<void>(
    context: context,
    builder: (c) => Directionality(
      textDirection: s.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: AlertDialog(
        title: Text(existing == null ? s.newCategory : s.editCategory),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                key: const Key('cat-name'),
                controller: name,
                decoration: InputDecoration(labelText: s.name),
              ),
              TextField(
                key: const Key('cat-subtitle'),
                controller: sub,
                decoration: InputDecoration(labelText: s.shortDescription),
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
          TextButton(onPressed: () => Navigator.pop(c), child: Text(s.cancel)),
          _SaveButton(
            key: const Key('save-category'),
            s: s,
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
  const _SaveButton({super.key, required this.onSave, required this.s});
  final Future<void> Function() onSave;
  final StoreAdminStrings s;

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
    child: Text(_saving ? widget.s.saving : widget.s.save),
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
  final s = StoreAdminStrings.forAppLanguage;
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
      textDirection: s.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: StatefulBuilder(
        builder: (c, set) => AlertDialog(
          title: Text(existing == null ? s.newProduct : s.editProduct),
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
                  decoration: InputDecoration(labelText: s.category),
                ),
                TextField(
                  key: const Key('prod-name'),
                  controller: name,
                  decoration: InputDecoration(labelText: s.name),
                ),
                TextField(
                  key: const Key('prod-brand'),
                  controller: brand,
                  decoration: InputDecoration(labelText: s.brand),
                ),
                TextField(
                  key: const Key('prod-desc'),
                  controller: desc,
                  decoration: InputDecoration(labelText: s.description),
                ),
                TextField(
                  key: const Key('prod-price'),
                  controller: price,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: s.price),
                ),
                TextField(
                  key: const Key('prod-old-price'),
                  controller: old,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(labelText: s.oldPriceOptional),
                ),
                TextField(
                  key: const Key('prod-sizes'),
                  controller: sizes,
                  decoration: InputDecoration(labelText: s.sizes),
                ),
                TextField(
                  key: const Key('prod-colors'),
                  controller: colors,
                  decoration: InputDecoration(labelText: s.colors),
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
                  title: Text(s.isNew),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: Text(s.cancel),
            ),
            _SaveButton(
              key: const Key('save-product'),
              s: s,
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
