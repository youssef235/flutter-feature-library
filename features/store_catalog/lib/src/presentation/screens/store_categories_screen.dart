import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_product.dart';
import '../cubit/store_catalog_cubit.dart';
import '../widgets/store_format.dart';
import 'store_listing_screen.dart';

/// The categories directory (design s2): الأقسام, the season-offer strip,
/// and one row per department with its product count.
class StoreCategoriesScreen extends StatelessWidget {
  const StoreCategoriesScreen({super.key});

  void _open(BuildContext context, StoreCategory category) {
    final cubit = context.read<StoreCatalogCubit>();
    cubit.openCategory(category);
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => BlocProvider.value(
          value: cubit, child: const StoreListingScreen()),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: const Text('الأقسام'), centerTitle: true),
        body: BlocBuilder<StoreCatalogCubit, StoreCatalogState>(
          builder: (context, state) {
            final home = state.home;
            if (home == null) {
              return const Center(child: CircularProgressIndicator());
            }
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      Colors.deepPurple.withValues(alpha: 0.35),
                      Colors.deepPurple.withValues(alpha: 0.15),
                    ]),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('تخفيضات نهاية الموسم',
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w900)),
                      SizedBox(height: 4),
                      Text('لحد ٥٠٪ على ٢٤٠ منتج',
                          style: TextStyle(fontSize: 11)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                for (final c in home.categories)
                  Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            Colors.deepPurple.withValues(alpha: 0.15),
                        child: const Icon(Icons.category_outlined,
                            color: Colors.deepPurple, size: 20),
                      ),
                      title: Text(c.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.w800, fontSize: 13)),
                      subtitle: Text(c.subtitle,
                          style: const TextStyle(fontSize: 11)),
                      trailing: Text(
                          '${formatCount(c.productCount)} منتج',
                          style: const TextStyle(
                              fontSize: 11, color: Colors.deepPurple)),
                      onTap: () => _open(context, c),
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
