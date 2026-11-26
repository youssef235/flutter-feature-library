import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/repositories/store_catalog_repository.dart';
import '../cubit/store_catalog_cubit.dart';
import '../widgets/store_format.dart';
import 'store_product_screen.dart';

/// Free-text search (design s5): search field, sort chips, the
/// "ترند دلوقتي" chips, and the suggested-results rows.
class StoreSearchScreen extends StatefulWidget {
  const StoreSearchScreen({super.key});

  @override
  State<StoreSearchScreen> createState() => _StoreSearchScreenState();
}

class _StoreSearchScreenState extends State<StoreSearchScreen> {
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<StoreCatalogCubit>().openSearch();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(centerTitle: true, title: const Text('البحث')),
        body: BlocBuilder<StoreCatalogCubit, StoreCatalogState>(
          builder: (context, state) {
            final cubit = context.read<StoreCatalogCubit>();
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TextField(
                  controller: _controller,
                  textInputAction: TextInputAction.search,
                  decoration: const InputDecoration(
                    hintText: 'دوّر على منتج…',
                    prefixIcon: Icon(Icons.search),
                  ),
                  onSubmitted: (q) => cubit.search(q),
                  onChanged: (q) => cubit.search(q),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final sort in StoreSort.values)
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: ChoiceChip(
                            label: Text(sort.arabicLabel,
                                style: const TextStyle(fontSize: 11)),
                            selected: state.searchSort == sort,
                            onSelected: (_) => cubit.search(
                                state.searchQuery, sort: sort),
                          ),
                        ),
                    ],
                  ),
                ),
                if (state.searchQuery.isEmpty) ...[
                  const SizedBox(height: 12),
                  const Text('ترند دلوقتي',
                      style: TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: [
                      for (final trend in state.searchTrends)
                        ActionChip(
                          label: Text(trend,
                              style: const TextStyle(fontSize: 10.5)),
                          onPressed: () {
                            _controller.text = trend;
                            cubit.search(trend);
                          },
                        ),
                    ],
                  ),
                ] else ...[
                  const SizedBox(height: 10),
                  Text(
                    '${state.searchQuery} · '
                    '${formatCount(state.searchResults.length)} نتيجة',
                    style: const TextStyle(
                        fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ],
                const SizedBox(height: 12),
                if (state.searchStatus == StoreCatalogStatus.loading)
                  const Center(child: CircularProgressIndicator())
                else if (state.searchStatus == StoreCatalogStatus.failure)
                  Center(child: Text(state.errorMessage ?? 'حصل خطأ'))
                else if (state.searchQuery.isNotEmpty) ...[
                  const Text('نتائج مقترحة',
                      style: TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  if (state.searchResults.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(child: Text('مفيش نتائج مطابقة')),
                    )
                  else
                    for (final p in state.searchResults)
                      Card(
                        child: ListTile(
                          title: Text(p.name,
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800)),
                          subtitle: Text(
                              '★ ${arabicDigits(p.rating.toString())}',
                              style: const TextStyle(fontSize: 10.5)),
                          trailing: Text(formatPrice(p.price),
                              style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w800)),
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
                      ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
