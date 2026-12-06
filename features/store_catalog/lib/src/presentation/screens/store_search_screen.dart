import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/repositories/store_catalog_repository.dart';
import '../cubit/store_catalog_cubit.dart';
import '../widgets/store_format.dart';
import '../widgets/store_grid.dart';
import '../widgets/store_product_card.dart';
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
    return MidnightScaffold(
      tint: MidnightTint.violet,
      child: Column(
        children: [
          const MidnightAppBar(title: 'البحث'),
          Expanded(
            child: BlocBuilder<StoreCatalogCubit, StoreCatalogState>(
              builder: (context, state) {
                final cubit = context.read<StoreCatalogCubit>();
                final width = MediaQuery.sizeOf(context).width;
                final columns = storeGridColumns(width);
                final wide = width >= AppBreakpoints.expanded;
                final inset = AppFrameInsets.forWidth(width, maxWidth: 1120);
                return ListView(
                  padding: EdgeInsets.fromLTRB(inset, 4, inset, 20),
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Midnight.glass,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: MidnightTint.violet.acc.withValues(
                            alpha: 0.600,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.search, size: 18, color: _violet),
                          const SizedBox(width: 10),
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              textInputAction: TextInputAction.search,
                              style: TextStyle(
                                color: Midnight.ink,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                              decoration: InputDecoration(
                                border: InputBorder.none,
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                filled: false,
                                hintText: 'دوّر على منتج…',
                                hintStyle: TextStyle(
                                  color: Midnight.muted,
                                  fontSize: 12,
                                ),
                              ),
                              onSubmitted: (q) => cubit.search(q),
                              onChanged: (q) => cubit.search(q),
                            ),
                          ),
                          if (state.searchQuery.isNotEmpty)
                            Text(
                              '${formatCount(state.searchResults.length)} نتيجة',
                              style: TextStyle(
                                fontSize: 10,
                                color: Midnight.muted,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final sort in StoreSort.values)
                          GestureDetector(
                            onTap: () =>
                                cubit.search(state.searchQuery, sort: sort),
                            child: _Chip(
                              sort.arabicLabel,
                              on: state.searchSort == sort,
                            ),
                          ),
                      ],
                    ),
                    if (state.searchQuery.isEmpty &&
                        state.searchTrends.isNotEmpty) ...[
                      const SizedBox(height: 20),
                      Text(
                        'ترند دلوقتي',
                        style: TextStyle(
                          color: Midnight.ink,
                          fontSize: wide ? 18 : 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 9,
                        runSpacing: 9,
                        children: [
                          for (final trend in state.searchTrends)
                            GestureDetector(
                              onTap: () {
                                _controller.text = trend;
                                cubit.search(trend);
                              },
                              child: _Chip(trend, on: false, big: true),
                            ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 18),
                    if (state.searchStatus == StoreCatalogStatus.loading)
                      const Center(child: CircularProgressIndicator())
                    else if (state.searchStatus == StoreCatalogStatus.failure)
                      ErrorRetry(
                        message: state.errorMessage ?? 'حصل خطأ',
                        onRetry: context.read<StoreCatalogCubit>().retry,
                      )
                    else if (state.searchQuery.isNotEmpty) ...[
                      Text(
                        'نتائج مقترحة',
                        style: TextStyle(
                          color: Midnight.ink,
                          fontSize: wide ? 18 : 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (state.searchResults.isEmpty)
                        const EmptyState(
                          keyName: 'search.empty',
                          icon: Icons.search_off_rounded,
                          title: 'مفيش نتائج مطابقة',
                          message: 'جرّب كلمة أقصر أو اسم ماركة.',
                          hint: 'أو اتفرج على الأقسام وترند دلوقتي فوق.',
                        )
                      else
                        GridView.count(
                          crossAxisCount: columns,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: storeGridRatio(columns),
                          children: [
                            for (final p in state.searchResults)
                              StoreProductCard(
                                product: p,
                                isFavorite: state.favoriteIds.contains(p.id),
                                onFavorite: () => cubit.toggleFavorite(p),
                                onTap: () {
                                  cubit.openProduct(p.id);
                                  Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (_) => BlocProvider.value(
                                        value: cubit,
                                        child: const StoreProductScreen(),
                                      ),
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                    ],
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

Color get _violet => MidnightTint.violet.acc;

class _Chip extends StatelessWidget {
  const _Chip(this.label, {required this.on, this.big = false});
  final String label;
  final bool on;
  final bool big;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(
      horizontal: big ? 16 : 14,
      vertical: big ? 12 : 10,
    ),
    decoration: BoxDecoration(
      color: on
          ? MidnightTint.violet.acc.withValues(alpha: 0.180)
          : Midnight.glass2,
      borderRadius: BorderRadius.circular(big ? 14 : 12),
      border: Border.all(color: on ? _violet : Midnight.line),
    ),
    child: Text(
      label,
      style: TextStyle(
        fontSize: big ? 11.5 : 11,
        fontWeight: FontWeight.w800,
        color: on ? const Color(0xFFC4B5FD) : Midnight.ink,
      ),
    ),
  );
}
