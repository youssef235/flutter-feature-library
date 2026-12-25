import 'package:app_core/app_core.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/entities/admin_collection.dart' show AdminImagePicker;
import 'store_admin.dart';
import 'store_admin_cubit.dart';
import 'store_admin_dialogs.dart';
import 'store_admin_header.dart';
import 'store_admin_metrics.dart';
import 'store_admin_orders.dart';
import 'store_admin_strings.dart';
import 'store_admin_tables.dart';

/// Owner screen: three tabs (الأقسام / المنتجات / الطلبات). Mount it with a
/// [StoreAdminCubit] already provided above, or use [StoreAdminScreen.create].
/// One tab of the owner screen. [id] is `categories`, `products` or `orders`.
class StoreAdminTab {
  const StoreAdminTab(this.id, this.label);
  final String id;
  final String label;

  /// The three tabs named in [s]'s language.
  static List<StoreAdminTab> defaultsFor(StoreAdminStrings s) => [
    StoreAdminTab('categories', s.tabSections),
    StoreAdminTab('products', s.tabProducts),
    StoreAdminTab('orders', s.tabOrders),
  ];

  /// The app's website. Not a store collection: the host supplies the page,
  /// and the tab is hidden when it does not, so no owner sees an empty tab.
  static StoreAdminTab siteFor(StoreAdminStrings s) =>
      StoreAdminTab('site', s.siteTab);

  /// The tabs for an app's saved dashboard (`order`, `hidden`, `labels`, keyed
  /// by `store_catalog.categories`, `store_catalog.products` and
  /// `store_orders.orders`). Nothing saved gives the three default tabs. A tab the saved
  /// order does not mention keeps its place after the listed ones, so an app
  /// never loses its orders just because the layout predates them.
  static List<StoreAdminTab> fromSettings(
    Object? dashboard, [
    StoreAdminStrings? language,
  ]) {
    final s = language ?? StoreAdminStrings.ar;
    if (dashboard is! Map) return defaultsFor(s);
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
    final base = defaultsFor(s);
    final byFull = {for (final d in base) ids[d.id]!: d};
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
    return out.isEmpty ? defaultsFor(s) : out;
  }
}

class StoreAdminScreen extends StatelessWidget {
  const StoreAdminScreen({
    super.key,
    this.storeName,
    this.imagePicker,
    this.tabs,
    this.siteBuilder,
  });

  /// The app's own name, shown in the header so an owner with several stores
  /// knows which one he is editing. Null uses the app's own word for a store.
  final String? storeName;

  /// Which tabs show, in order, with their names. Null uses the app's
  /// language.
  final List<StoreAdminTab>? tabs;

  /// Builds the website tab. Null hides that tab: an app whose host cannot
  /// reach the site API never shows a button that cannot work.
  final Widget Function(BuildContext context)? siteBuilder;

  /// Host-supplied file chooser; null hides the upload buttons (URL only).
  final AdminImagePicker? imagePicker;

  static Widget create({
    required StoreAdminRepository repository,
    required String appId,
    String? storeName,
    AdminImagePicker? imagePicker,
    List<StoreAdminTab>? tabs,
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
    final str = StoreAdminStrings.forAppLanguage;
    final tabs = this.tabs ?? StoreAdminTab.defaultsFor(str);
    // The website tab is not a store collection, so it is not part of
    // [StoreAdminTab.fromSettings]: it joins the bar here, and only when the
    // host actually supplied the page.
    final shown = [
      for (final t in tabs)
        if (t.id != 'site') t,
      if (siteBuilder != null) StoreAdminTab.siteFor(str),
    ];
    return Directionality(
      textDirection: str.isArabic ? TextDirection.rtl : TextDirection.ltr,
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
                    tooltip: str.back,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    onPressed: () => Navigator.of(context).maybePop(),
                  )
                : null,
            title: BlocBuilder<StoreAdminCubit, StoreAdminState>(
              builder: (context, s) => StoreAdminHeader(
                storeName: storeName ?? str.myStore,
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
    final str = StoreAdminStrings.forAppLanguage;
    if (s.status == StoreAdminStatus.loading) return const LoadingPanel();
    if (s.status == StoreAdminStatus.failure) {
      return ErrorPanel(
        message: s.message ?? str.genericError,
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
    final s = StoreAdminStrings.forAppLanguage;
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add-category'),
        onPressed: () => showCategoryDialog(context, cubit, picker: picker),
        icon: const Icon(Icons.add),
        label: Text(s.newCategory),
      ),
      body: state.categories.isEmpty
          ? EmptyStatePanel(
              key: const Key('empty-categories'),
              icon: Icons.category_outlined,
              title: s.noCategories,
              hint: s.noCategoriesHint,
            )
          : TablePage(
              header: [
                const HeaderCell('', width: 48),
                Expanded(child: HeaderCell(s.category)),
                HeaderCell(s.productCountHeader, width: 110),
                const HeaderCell('', width: 56),
              ],
              rowCount: state.categories.length,
              searchHint: s.searchCategories,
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
                        tooltip: s.deleteCategory,
                        icon: const Icon(Icons.delete_outline, size: 18),
                        onPressed: () async {
                          if (await confirmAdmin(
                            context,
                            s.confirmDeleteCategory(c.name),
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
    final s = StoreAdminStrings.forAppLanguage;
    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('add-product'),
        onPressed: state.categories.isEmpty
            ? () => ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(s.addSectionFirst)))
            : () => showProductDialog(
                context,
                cubit,
                state.categories,
                picker: picker,
              ),
        icon: const Icon(Icons.add),
        label: Text(s.newProduct),
      ),
      body: state.products.isEmpty
          ? EmptyStatePanel(
              key: const Key('empty-products'),
              icon: Icons.inventory_2_outlined,
              title: s.noProducts,
              hint: state.categories.isEmpty
                  ? s.noProductsNoSectionHint
                  : s.noProductsHint,
            )
          : TablePage(
              header: [
                const HeaderCell('', width: 48),
                Expanded(child: HeaderCell(s.productHeader)),
                HeaderCell(s.priceHeader(AppMoney.currency.symbol), width: 110),
                HeaderCell(s.soldHeader, width: 90),
                HeaderCell('', width: 56),
              ],
              rowCount: state.products.length,
              searchHint: s.searchProducts,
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
                        tooltip: s.deleteProduct,
                        icon: const Icon(Icons.delete_outline, size: 18),
                        onPressed: () async {
                          if (await confirmAdmin(
                            context,
                            s.confirmDeleteProduct(p.name),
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
