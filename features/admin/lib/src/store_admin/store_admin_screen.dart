import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/entities/admin_collection.dart'
    show AdminImagePicker, AdminPickedImage;
import 'store_admin.dart';
import 'store_admin_cubit.dart';
import 'store_admin_metrics.dart';
import 'store_admin_tables.dart';

/// Owner screen: three tabs (الأقسام / المنتجات / الطلبات). Mount it with a
/// [StoreAdminCubit] already provided above, or use [StoreAdminScreen.create].
/// One tab of the owner screen. [id] is `categories`, `products` or `orders`.
class StoreAdminTab {
  const StoreAdminTab(this.id, this.label);
  final String id;
  final String label;

  static const defaults = [
    StoreAdminTab('categories', 'الأقسام'),
    StoreAdminTab('products', 'المنتجات'),
    StoreAdminTab('orders', 'الطلبات'),
  ];

  /// The tabs for an app's saved dashboard (`order`, `hidden`, `labels`, keyed
  /// by `store_catalog.categories`, `store_catalog.products` and
  /// `store_orders.orders`). Nothing saved gives [defaults]. A tab the saved
  /// order does not mention keeps its place after the listed ones, so an app
  /// never loses its orders just because the layout predates them.
  static List<StoreAdminTab> fromSettings(Object? dashboard) {
    if (dashboard is! Map) return defaults;
    const ids = {
      'categories': 'store_catalog.categories',
      'products': 'store_catalog.products',
      'orders': 'store_orders.orders',
    };
    List<String> strings(Object? v) =>
        v is List ? v.whereType<String>().toList() : const [];
    final order = strings(dashboard['order']);
    final hidden = strings(dashboard['hidden']).toSet();
    final labels = dashboard['labels'];
    final byFull = {for (final d in defaults) ids[d.id]!: d};
    final out = <StoreAdminTab>[];
    for (final full in [
      ...order.where(byFull.containsKey),
      ...ids.values.where((f) => !order.contains(f)),
    ]) {
      if (hidden.contains(full)) continue;
      final base = byFull[full]!;
      final custom = labels is Map ? labels[full] : null;
      out.add(
        custom is String && custom.trim().isNotEmpty
            ? StoreAdminTab(base.id, custom.trim())
            : base,
      );
    }
    return out.isEmpty ? defaults : out;
  }
}

class StoreAdminScreen extends StatelessWidget {
  const StoreAdminScreen({
    super.key,
    this.imagePicker,
    this.tabs = StoreAdminTab.defaults,
  });

  /// Which tabs show, in order, with their names.
  final List<StoreAdminTab> tabs;

  /// Host-supplied file chooser; null hides the upload buttons (URL only).
  final AdminImagePicker? imagePicker;

  static Widget create({
    required StoreAdminRepository repository,
    required String appId,
    AdminImagePicker? imagePicker,
    List<StoreAdminTab> tabs = StoreAdminTab.defaults,
  }) => BlocProvider(
    create: (_) =>
        StoreAdminCubit(repository: repository, appId: appId)..load(),
    child: StoreAdminScreen(imagePicker: imagePicker, tabs: tabs),
  );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: DefaultTabController(
        length: tabs.length,
        child: Scaffold(
          appBar: AppBar(
            toolbarHeight: 66,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            elevation: 0,
            titleSpacing: 20,
            title: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: scheme.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.storefront_outlined,
                    size: 20,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'إدارة المتجر',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        'طلباتك وأقسامك ومنتجاتك في مكان واحد',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          color: scheme.onSurface.withValues(alpha: 0.55),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(56),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1040),
                  child: Container(
                    margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF3F4FA),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: TabBar(
                      dividerColor: Colors.transparent,
                      indicatorSize: TabBarIndicatorSize.tab,
                      indicator: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(11),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x14000000),
                            blurRadius: 8,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      labelColor: scheme.primary,
                      unselectedLabelColor: const Color(0xFF6B7280),
                      labelStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                      unselectedLabelStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      tabs: [
                        for (final t in tabs) Tab(height: 38, text: t.label),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          body: BlocConsumer<StoreAdminCubit, StoreAdminState>(
            listenWhen: (a, b) => b.message != null && a.message != b.message,
            listener: (context, s) => ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(s.message!))),
            builder: (context, s) {
              if (s.status == StoreAdminStatus.loading) {
                return const LoadingPanel();
              }
              if (s.status == StoreAdminStatus.failure) {
                return ErrorPanel(
                  message: s.message ?? 'حصلت مشكلة، حاول مرة أخرى.',
                  onRetry: context.read<StoreAdminCubit>().load,
                );
              }
              return Column(
                children: [
                  MetricsStrip(state: s),
                  const SizedBox(height: 12),
                  Expanded(
                    child: TabBarView(
                      children: [
                        for (final t in tabs)
                          switch (t.id) {
                            'categories' => _Categories(
                              state: s,
                              picker: imagePicker,
                            ),
                            'products' => _Products(
                              state: s,
                              picker: imagePicker,
                            ),
                            _ => _Orders(state: s),
                          },
                      ],
                    ),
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
          ? EmptyStatePanel(
              key: const Key('empty-categories'),
              icon: Icons.category_outlined,
              title: 'مفيش أقسام لسه. أضف أول قسم.',
              hint: 'الأقسام بترتّب منتجات متجرك. اضغط "قسم جديد".',
            )
          : TablePage(
              header: const [
                HeaderCell('', width: 48),
                Expanded(child: HeaderCell('القسم')),
                HeaderCell('عدد المنتجات', width: 110),
                HeaderCell('', width: 56),
              ],
              rowCount: state.categories.length,
              searchHint: 'ابحث باسم القسم...',
              searchKey: const Key('search-categories'),
              searchText: (i) {
                final c = state.categories[i];
                return '${c.name} ${c.subtitle}';
              },
              rowBuilder: (context, i) {
                final c = state.categories[i];
                return PanelRow(
                  key: Key('category-${c.id}'),
                  last: i == state.categories.length - 1,
                  onTap: () => _categoryDialog(
                    context,
                    cubit,
                    existing: c,
                    picker: picker,
                  ),
                  children: [
                    SizedBox(
                      width: 48,
                      child: RowThumb(
                        url: c.imageUrl,
                        fallbackIcon: Icons.category_outlined,
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          NameCell(c.name),
                          if (c.subtitle.trim().isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(top: 3),
                              child: Text(
                                c.subtitle.trim(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: Color(0xFF9CA3AF),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    BodyCell('${c.productCount}', width: 110),
                    SizedBox(
                      width: 56,
                      child: IconButton(
                        key: Key('delete-category-${c.id}'),
                        tooltip: 'حذف القسم',
                        icon: const Icon(Icons.delete_outline, size: 18),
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
                );
              },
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
          ? EmptyStatePanel(
              key: const Key('empty-products'),
              icon: Icons.inventory_2_outlined,
              title: 'مفيش منتجات لسه.',
              hint: state.categories.isEmpty
                  ? 'أضف قسم الأول، وبعدها أضف منتجاتك.'
                  : 'اضغط "منتج جديد" وأضف أول منتج.',
            )
          : TablePage(
              header: const [
                HeaderCell('', width: 48),
                Expanded(child: HeaderCell('المنتج')),
                HeaderCell('السعر (ج.م)', width: 110),
                HeaderCell('اتباع', width: 90),
                HeaderCell('', width: 56),
              ],
              rowCount: state.products.length,
              searchHint: 'ابحث باسم المنتج أو الماركة...',
              searchKey: const Key('search-products'),
              searchText: (i) {
                final p = state.products[i];
                return '${p.name} ${p.brand}';
              },
              rowBuilder: (context, i) {
                final p = state.products[i];
                return PanelRow(
                  key: Key('product-${p.id}'),
                  last: i == state.products.length - 1,
                  onTap: () => _productDialog(
                    context,
                    cubit,
                    state.categories,
                    existing: p,
                    picker: picker,
                  ),
                  children: [
                    SizedBox(
                      width: 48,
                      child: RowThumb(
                        url: p.imageUrl,
                        fallbackIcon: Icons.inventory_2_outlined,
                      ),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          NameCell(p.name),
                          if (p.brand.isNotEmpty)
                            Text(
                              p.brand,
                              style: const TextStyle(
                                fontSize: 10.5,
                                color: Color(0xFF9CA3AF),
                              ),
                            ),
                        ],
                      ),
                    ),
                    BodyCell('${p.price}', width: 110),
                    BodyCell('${p.soldCount}', width: 90),
                    SizedBox(
                      width: 56,
                      child: IconButton(
                        key: Key('delete-product-${p.id}'),
                        tooltip: 'حذف المنتج',
                        icon: const Icon(Icons.delete_outline, size: 18),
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
                );
              },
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


/// The order status as a tinted chip, so a shop owner reads the state at a
/// glance instead of parsing a grey word.
class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final StoreOrderStatus status;

  @override
  Widget build(BuildContext context) {
    final (fg, bg) = switch (status) {
      StoreOrderStatus.preparing => (
        const Color(0xFFB45309),
        const Color(0xFFFEF3C7),
      ),
      StoreOrderStatus.onTheWay => (
        const Color(0xFF1D4ED8),
        const Color(0xFFDBEAFE),
      ),
      StoreOrderStatus.delivered => (
        const Color(0xFF047857),
        const Color(0xFFD1FAE5),
      ),
      StoreOrderStatus.canceled => (
        const Color(0xFFB91C1C),
        const Color(0xFFFEE2E2),
      ),
    };
    return Container(
      key: Key('order-status-${status.wire}'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: fg,
        ),
      ),
    );
  }
}

class _Orders extends StatelessWidget {
  const _Orders({required this.state});
  final StoreAdminState state;

  @override
  Widget build(BuildContext context) {
    if (state.orders.isEmpty) {
      return const EmptyStatePanel(
        key: Key('empty-orders'),
        icon: Icons.receipt_long_outlined,
        title: 'مفيش طلبات لسه.',
        hint: 'أي طلب جديد من تطبيقك هيظهر هنا.',
      );
    }
    final cubit = context.read<StoreAdminCubit>();
    return TablePage(
      header: const [
        Expanded(child: HeaderCell('الطلب')),
        HeaderCell('الإجمالي (ج.م)', width: 110),
        HeaderCell('الحالة', width: 120),
        HeaderCell('', width: 56),
      ],
      rowCount: state.orders.length,
      searchHint: 'ابحث برقم الطلب أو الحالة...',
      searchKey: const Key('search-orders'),
      searchText: (i) {
        final o = state.orders[i];
        return '${o.number} ${o.status.label} ${o.total}';
      },
      rowBuilder: (context, i) {
        final o = state.orders[i];
        return PanelRow(
          key: Key('order-${o.orderId}'),
          last: i == state.orders.length - 1,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  NameCell('طلب #${o.number}'),
                  Text(
                    '${o.itemCount} عنصر',
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: Color(0xFF9CA3AF),
                    ),
                  ),
                ],
              ),
            ),
            BodyCell('${o.total}', width: 110),
            SizedBox(
              width: 120,
              child: Center(child: _StatusChip(status: o.status)),
            ),
            SizedBox(
              width: 56,
              child: o.status.next.isEmpty
                  ? const SizedBox.shrink()
                  : PopupMenuButton<StoreOrderStatus>(
                      key: Key('status-${o.orderId}'),
                      tooltip: 'تغيير حالة الطلب',
                      onSelected: (s) => cubit.setOrderStatus(o.orderId, s),
                      itemBuilder: (_) => [
                        for (final s in o.status.next)
                          PopupMenuItem(value: s, child: Text(s.label)),
                      ],
                    ),
            ),
          ],
        );
      },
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
  static const _maxBytes = 5 * 1024 * 1024;
  static const _allowed = ['png', 'jpg', 'jpeg', 'webp', 'gif'];

  bool _uploading = false;
  String? _error;

  String get _key => widget.fieldKey is ValueKey<String>
      ? (widget.fieldKey as ValueKey<String>).value
      : 'image';

  static String _ext(String name) {
    final i = name.lastIndexOf('.');
    return i < 0 ? '' : name.substring(i + 1).toLowerCase();
  }

  /// What the platform's media endpoint will refuse, refused here first so the
  /// owner reads Arabic instead of a round trip.
  String? _reject(AdminPickedImage img) {
    if (img.bytes.isEmpty) return 'الملف فاضي. اختار صورة تانية.';
    if (!_allowed.contains(_ext(img.filename))) {
      return 'نوع الصورة مش مدعوم. المسموح: PNG أو JPEG أو WebP أو GIF.';
    }
    if (img.bytes.length > _maxBytes) {
      return 'الصورة أكبر من 5 ميجا. صغّرها وارفعها تاني.';
    }
    return null;
  }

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
    final rejected = _reject(img);
    if (rejected != null) {
      setState(() => _error = rejected);
      return;
    }
    setState(() => _uploading = true);
    try {
      final url = await widget.cubit.uploadImage(img);
      if (mounted) {
        setState(() {
          widget.controller.text = url;
          _error = null;
        });
      }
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
        const SizedBox(height: 8),
        Container(
          height: 132,
          decoration: BoxDecoration(
            color: const Color(0xFFF7F7FB),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0xFFE7E7EF)),
          ),
          clipBehavior: Clip.antiAlias,
          child: valid
              ? Image.network(
                  url,
                  key: Key('$_key-preview'),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const Center(
                    child: Icon(Icons.broken_image_outlined, size: 22),
                  ),
                )
              : Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 22,
                        color: Color(0xFF9CA3AF),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'صورة PNG أو JPEG أو WebP أو GIF، لحد 5 ميجا',
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: Color(0xFF9CA3AF),
                        ),
                      ),
                    ],
                  ),
                ),
        ),
        if (widget.picker != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              children: [
                OutlinedButton.icon(
                  key: Key('$_key-upload'),
                  onPressed: _uploading ? null : _upload,
                  icon: _uploading
                      ? const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.upload_outlined, size: 16),
                  label: Text(
                    _uploading
                        ? 'بيترفع...'
                        : valid
                        ? 'غيّر الصورة'
                        : 'ارفع صورة من الجهاز',
                  ),
                ),
                if (valid) ...[
                  const SizedBox(width: 8),
                  TextButton(
                    key: Key('$_key-clear'),
                    onPressed: _uploading
                        ? null
                        : () => setState(() => widget.controller.clear()),
                    child: const Text('شيل الصورة'),
                  ),
                ],
              ],
            ),
          ),
        if (_error != null)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              _error!,
              key: const Key('image-upload-error'),
              style: TextStyle(
                fontSize: 11.5,
                color: Theme.of(context).colorScheme.error,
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
      ],
    );
  }
}
