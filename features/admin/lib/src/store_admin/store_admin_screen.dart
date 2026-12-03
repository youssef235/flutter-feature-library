import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/entities/admin_collection.dart'
    show AdminImagePicker, AdminPickedImage;
import 'store_admin.dart';
import 'store_admin_cubit.dart';

/// Owner screen: three tabs (الأقسام / المنتجات / الطلبات). Mount it with a
/// [StoreAdminCubit] already provided above, or use [StoreAdminScreen.create].
class StoreAdminScreen extends StatelessWidget {
  const StoreAdminScreen({super.key, this.imagePicker});

  /// Host-supplied file chooser; null hides the upload buttons (URL only).
  final AdminImagePicker? imagePicker;

  static Widget create({
    required StoreAdminRepository repository,
    required String appId,
    AdminImagePicker? imagePicker,
  }) => BlocProvider(
    create: (_) =>
        StoreAdminCubit(repository: repository, appId: appId)..load(),
    child: StoreAdminScreen(imagePicker: imagePicker),
  );

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: DefaultTabController(
        length: 3,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('إدارة المتجر'),
            bottom: const TabBar(
              tabs: [
                Tab(text: 'الأقسام'),
                Tab(text: 'المنتجات'),
                Tab(text: 'الطلبات'),
              ],
            ),
          ),
          body: BlocConsumer<StoreAdminCubit, StoreAdminState>(
            listenWhen: (a, b) => b.message != null && a.message != b.message,
            listener: (context, s) => ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(s.message!))),
            builder: (context, s) {
              if (s.status == StoreAdminStatus.loading) {
                return const Center(child: CircularProgressIndicator());
              }
              if (s.status == StoreAdminStatus.failure) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(s.message ?? 'حصلت مشكلة، حاول مرة أخرى.'),
                      const SizedBox(height: 8),
                      FilledButton(
                        onPressed: context.read<StoreAdminCubit>().load,
                        child: const Text('إعادة المحاولة'),
                      ),
                    ],
                  ),
                );
              }
              return TabBarView(
                children: [
                  _Categories(state: s, picker: imagePicker),
                  _Products(state: s, picker: imagePicker),
                  _Orders(state: s),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

Future<bool> _confirm(BuildContext context, String text) async {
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

class _Categories extends StatelessWidget {
  const _Categories({required this.state, this.picker});
  final AdminImagePicker? picker;
  final StoreAdminState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StoreAdminCubit>();
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add-category'),
        onPressed: () => _categoryDialog(context, cubit, picker: picker),
        icon: const Icon(Icons.add),
        label: const Text('قسم جديد'),
      ),
      body: state.categories.isEmpty
          ? const Center(child: Text('مفيش أقسام لسه. أضف أول قسم.'))
          : ListView(
              children: [
                for (final c in state.categories)
                  ListTile(
                    key: Key('category-${c.id}'),
                    title: Text(c.name),
                    subtitle: Text('${c.productCount} منتج'),
                    onTap: () => _categoryDialog(
                      context,
                      cubit,
                      existing: c,
                      picker: picker,
                    ),
                    trailing: IconButton(
                      key: Key('delete-category-${c.id}'),
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        if (await _confirm(
                          context,
                          'تحذف القسم "${c.name}"؟',
                        )) {
                          await cubit.deleteCategory(c.id);
                        }
                      },
                    ),
                  ),
              ],
            ),
    );
  }
}

Future<void> _categoryDialog(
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
              _ImageField(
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
          FilledButton(
            key: const Key('save-category'),
            onPressed: () async {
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
            child: const Text('حفظ'),
          ),
        ],
      ),
    ),
  );
}

class _Products extends StatelessWidget {
  const _Products({required this.state, this.picker});
  final AdminImagePicker? picker;
  final StoreAdminState state;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StoreAdminCubit>();
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add-product'),
        onPressed: state.categories.isEmpty
            ? () => ScaffoldMessenger.of(
                context,
              ).showSnackBar(const SnackBar(content: Text('أضف قسم الأول.')))
            : () => _productDialog(
                context,
                cubit,
                state.categories,
                picker: picker,
              ),
        icon: const Icon(Icons.add),
        label: const Text('منتج جديد'),
      ),
      body: state.products.isEmpty
          ? const Center(child: Text('مفيش منتجات لسه.'))
          : ListView(
              children: [
                for (final p in state.products)
                  ListTile(
                    key: Key('product-${p.id}'),
                    title: Text(p.name),
                    subtitle: Text('${p.price} ج.م · تم بيع ${p.soldCount}'),
                    onTap: () => _productDialog(
                      context,
                      cubit,
                      state.categories,
                      existing: p,
                      picker: picker,
                    ),
                    trailing: IconButton(
                      key: Key('delete-product-${p.id}'),
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        if (await _confirm(
                          context,
                          'تحذف المنتج "${p.name}"؟',
                        )) {
                          await cubit.deleteProduct(p.id);
                        }
                      },
                    ),
                  ),
              ],
            ),
    );
  }
}

List<String> _split(String s) => [
  for (final e in s.split(','))
    if (e.trim().isNotEmpty) e.trim(),
];

Future<void> _productDialog(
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
                _ImageField(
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
            FilledButton(
              key: const Key('save-product'),
              onPressed: () async {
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
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    ),
  );
}

class _Orders extends StatelessWidget {
  const _Orders({required this.state});
  final StoreAdminState state;

  @override
  Widget build(BuildContext context) {
    if (state.orders.isEmpty) {
      return const Center(child: Text('مفيش طلبات لسه.'));
    }
    final cubit = context.read<StoreAdminCubit>();
    return ListView(
      children: [
        for (final o in state.orders)
          ListTile(
            key: Key('order-${o.orderId}'),
            title: Text('طلب #${o.number} · ${o.total} ج.م'),
            subtitle: Text('${o.status.label} · ${o.itemCount} عنصر'),
            trailing: o.status.next.isEmpty
                ? null
                : PopupMenuButton<StoreOrderStatus>(
                    key: Key('status-${o.orderId}'),
                    onSelected: (s) => cubit.setOrderStatus(o.orderId, s),
                    itemBuilder: (_) => [
                      for (final s in o.status.next)
                        PopupMenuItem(value: s, child: Text(s.label)),
                    ],
                  ),
          ),
      ],
    );
  }
}

/// Image URL field with an optional "upload from device" button and a live
/// preview. The picker is supplied by the host; without it only the URL box
/// shows.
class _ImageField extends StatefulWidget {
  const _ImageField({
    required this.fieldKey,
    required this.controller,
    required this.cubit,
    this.picker,
  });

  final Key fieldKey;
  final TextEditingController controller;
  final StoreAdminCubit cubit;
  final AdminImagePicker? picker;

  @override
  State<_ImageField> createState() => _ImageFieldState();
}

class _ImageFieldState extends State<_ImageField> {
  bool _uploading = false;
  String? _error;

  Future<void> _upload() async {
    final pick = widget.picker;
    if (pick == null) return;
    setState(() => _error = null);
    final AdminPickedImage? img;
    try {
      img = await pick();
    } catch (_) {
      if (mounted) setState(() => _error = 'مقدرتش أفتح الصور.');
      return;
    }
    if (img == null) return;
    setState(() => _uploading = true);
    try {
      final url = await widget.cubit.uploadImage(img);
      if (mounted) setState(() => widget.controller.text = url);
    } catch (e) {
      if (mounted) {
        setState(
          () => _error = e is StoreAdminException
              ? e.message
              : 'فشل رفع الصورة، حاول مرة أخرى.',
        );
      }
    } finally {
      if (mounted) setState(() => _uploading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final url = widget.controller.text.trim();
    final valid = url.startsWith('http://') || url.startsWith('https://');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (valid)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: SizedBox(
              height: 96,
              child: Image.network(
                url,
                key: Key(
                  '${(widget.fieldKey as ValueKey<String>).value}-preview',
                ),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    const Center(child: Icon(Icons.broken_image_outlined)),
              ),
            ),
          ),
        TextField(
          key: widget.fieldKey,
          controller: widget.controller,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            labelText: 'رابط الصورة (http/https)',
          ),
        ),
        if (widget.picker != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: Key('${(widget.fieldKey as ValueKey<String>).value}-upload'),
              onPressed: _uploading ? null : _upload,
              icon: _uploading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.upload_outlined),
              label: Text(_uploading ? 'بيترفع...' : 'ارفع صورة من الجهاز'),
            ),
          ),
        if (_error != null)
          Text(
            _error!,
            key: const Key('image-upload-error'),
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
      ],
    );
  }
}
