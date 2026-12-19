import 'package:app_core/app_core.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/entities/admin_collection.dart'
    show AdminImagePicker;
import 'store_admin.dart';
import 'store_admin_cubit.dart';
import 'store_admin_dialogs.dart';
import 'store_admin_header.dart';
import 'store_admin_metrics.dart';
import 'store_admin_orders.dart';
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

  /// The app's website. Not a store collection: the host supplies the page,
  /// and the tab is hidden when it does not, so no owner sees an empty tab.
  static const site = StoreAdminTab('site', 'الموقع');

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
    this.storeName = 'متجري',
    this.imagePicker,
    this.tabs = StoreAdminTab.defaults,
    this.siteBuilder,
  });

  /// The app's own name, shown in the header so an owner with several stores
  /// knows which one he is editing.
  final String storeName;

  /// Which tabs show, in order, with their names.
  final List<StoreAdminTab> tabs;

  /// Builds the website tab. Null hides that tab: an app whose host cannot
  /// reach the site API never shows a button that cannot work.
  final Widget Function(BuildContext context)? siteBuilder;

  /// Host-supplied file chooser; null hides the upload buttons (URL only).
  final AdminImagePicker? imagePicker;

  static Widget create({
    required StoreAdminRepository repository,
    required String appId,
    String storeName = 'متجري',
    AdminImagePicker? imagePicker,
    List<StoreAdminTab> tabs = StoreAdminTab.defaults,
    Widget Function(BuildContext context)? siteBuilder,
  }) => BlocProvider(
    create: (_) =>
        StoreAdminCubit(repository: repository, appId: appId)..load(),
    child: StoreAdminScreen(
      storeName: storeName,
      imagePicker: imagePicker,
      tabs: tabs,
      siteBuilder: siteBuilder,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    // The website tab is not a store collection, so it is not part of
    // [StoreAdminTab.fromSettings]: it joins the bar here, and only when the
    // host actually supplied the page.
    final shown = [
      for (final t in tabs)
        if (t.id != 'site') t,
      if (siteBuilder != null) StoreAdminTab.site,
    ];
    return Directionality(
      textDirection: TextDirection.rtl,
      child: DefaultTabController(
        length: shown.length,
        child: Scaffold(
          appBar: AppBar(
            toolbarHeight: 66,
            backgroundColor: Colors.white,
            surfaceTintColor: Colors.white,
            elevation: 0,
            titleSpacing: 20,
            // Material's own back button reads "Back" in English: the owner
            // sees an Arabic label instead.
            leading: Navigator.of(context).canPop()
                ? IconButton(
                    tooltip: 'رجوع',
                    icon: const Icon(Icons.arrow_forward_rounded),
                    onPressed: () => Navigator.of(context).maybePop(),
                  )
                : null,
            title: BlocBuilder<StoreAdminCubit, StoreAdminState>(
              builder: (context, s) => StoreAdminHeader(
                storeName: storeName,
                loadedAt: s.loadedAt,
                onRefresh: () => context.read<StoreAdminCubit>().load(),
              ),
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(56),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1180),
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
                      unselectedLabelColor: const Color(0xFF5A647C),
                      labelStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                      unselectedLabelStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                      tabs: [
                        for (final t in shown) Tab(height: 38, text: t.label),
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
            builder: (context, s) => TabBarView(
              children: [
                for (final t in shown)
                  t.id == 'site'
                      // The website is not store data: a store that fails to
                      // load must not hide the page that builds its site.
                      ? siteBuilder!(context)
                      : _storeTab(context, s, t),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// One store collection tab, with the loading and failure states the store
  /// API can put it in.
  Widget _storeTab(BuildContext context, StoreAdminState s, StoreAdminTab t) {
    if (s.status == StoreAdminStatus.loading) return const LoadingPanel();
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
          child: switch (t.id) {
            'categories' => _Categories(state: s, picker: imagePicker),
            'products' => _Products(state: s, picker: imagePicker),
            _ => OrdersTab(state: s),
          },
        ),
      ],
    );
  }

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
        onPressed: () => showCategoryDialog(context, cubit, picker: picker),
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
                  onTap: () => showCategoryDialog(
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
                                  fontSize: 11,
                                  color: Color(0xFF8A93A8),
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
                          if (await confirmAdmin(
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
            : () => showProductDialog(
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
              header: [
                const HeaderCell('', width: 48),
                const Expanded(child: HeaderCell('المنتج')),
                HeaderCell('السعر (${AppMoney.currency.symbol})', width: 110),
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
                  onTap: () => showProductDialog(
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
                                fontSize: 11,
                                color: Color(0xFF8A93A8),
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
                          if (await confirmAdmin(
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
