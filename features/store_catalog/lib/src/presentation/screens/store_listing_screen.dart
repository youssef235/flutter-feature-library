import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/repositories/store_catalog_repository.dart';
import '../cubit/store_catalog_cubit.dart';
import '../widgets/store_format.dart';
import '../widgets/store_product_card.dart';
import 'store_product_screen.dart';

/// One category's listing (design s3): title with count, sort chips
/// (الأكثر مبيعًا / السعر ↓ / الأحدث), filters affordance, 2-col grid.
class StoreListingScreen extends StatelessWidget {
  const StoreListingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(centerTitle: true, title:
            BlocBuilder<StoreCatalogCubit, StoreCatalogState>(
          builder: (context, state) {
            final c = state.listingCategory;
            return Text(c == null
                ? 'المنتجات'
                : '${c.name} · ${formatCount(c.productCount)} منتج');
          },
        )),
        body: BlocBuilder<StoreCatalogCubit, StoreCatalogState>(
          builder: (context, state) {
            if (state.listingStatus == StoreCatalogStatus.loading) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.listingStatus == StoreCatalogStatus.failure) {
              return Center(child: Text(state.errorMessage ?? 'حصل خطأ'));
            }
            final cubit = context.read<StoreCatalogCubit>();
            return Column(
              children: [
                SizedBox(
                  height: 46,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      for (final sort in StoreSort.values)
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: ChoiceChip(
                            label: Text(sort.arabicLabel,
                                style: const TextStyle(fontSize: 11)),
                            selected: state.listingSort == sort,
                            onSelected: (_) => cubit.changeSort(sort),
                          ),
                        ),
                      ActionChip(
                        avatar: const Icon(Icons.tune, size: 15),
                        label: const Text('فلاتر',
                            style: TextStyle(fontSize: 11)),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: GridView.count(
                    crossAxisCount: 2,
                    padding: const EdgeInsets.all(16),
                    mainAxisSpacing: 10,
                    crossAxisSpacing: 10,
                    childAspectRatio: 0.95,
                    children: [
                      for (final p in state.listingProducts)
                        StoreProductCard(
                          product: p,
                          onTap: () {
                            cubit.openProduct(p.id);
                            Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                    builder: (_) => BlocProvider.value(
                                        value: cubit,
                                        child:
                                            const StoreProductScreen())));
                          },
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
