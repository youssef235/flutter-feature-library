import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/repositories/store_catalog_repository.dart';
import '../cubit/store_catalog_cubit.dart';
import '../widgets/store_format.dart';
import '../widgets/store_sign_in_prompt.dart';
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
    return ScreenRefresh(
      onRefresh: () => context.read<StoreCatalogCubit>().refreshSearch(),
      color: Midnight.action,
      backgroundColor: Midnight.surface,
      child: MidnightScaffold(
        tint: MidnightTint.app,
        child: Column(
          children: [
            const MidnightAppBar(title: 'البحث'),
            Expanded(
              child: BlocBuilder<StoreCatalogCubit, StoreCatalogState>(
                builder: (context, state) {
                  final cubit = context.read<StoreCatalogCubit>();
                  final width = MediaQuery.sizeOf(context).width;
                  final columns = storeGridColumns(width);
                  final inset = AppFrameInsets.forWidth(width, maxWidth: 1120);
                  return ListView(
                    padding: EdgeInsets.fromLTRB(inset, 4, inset, 20),
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Midnight.line),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.search, size: 18, color: Midnight.muted),
                            const SizedBox(width: 10),
                            Expanded(
                              child: TextField(
                                controller: _controller,
                                textInputAction: TextInputAction.search,
                                style: MidnightType.body.copyWith(
                                  color: Midnight.ink,
                                ),
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  filled: false,
                                  isDense: true,
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                  hintText: 'دوّر على منتج…',
                                  hintStyle: MidnightType.body.copyWith(
                                    color: Midnight.muted.withValues(
                                      alpha: 0.62,
                                    ),
                                  ),
                                ),
                                onSubmitted: (q) => cubit.search(q),
                                onChanged: (q) => cubit.searchTyping(q),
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
                          style: MidnightType.section.copyWith(
                            color: Midnight.ink,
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
                        // The count belongs with the results it counts, not
                        // stranded in the search field's corner.
                        Row(
                          children: [
                            Text(
                              'نتائج البحث',
                              style: MidnightType.section.copyWith(
                                color: Midnight.ink,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              '${formatCount(state.searchResults.length)} نتيجة',
                              style: MidnightType.label.copyWith(
                                color: Midnight.muted,
                              ),
                            ),
                          ],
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
                                  onFavorite: () {
                                    if (!cubit.toggleFavorite(p)) {
                                      showFavoriteSignInPrompt(
                                        context,
                                        signInRoute: cubit.signInRoute,
                                      );
                                    }
                                  },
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
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip(this.label, {required this.on, this.big = false});
  final String label;
  final bool on;
  final bool big;

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(
      horizontal: big ? 14 : 12,
      vertical: big ? 10 : 9,
    ),
    decoration: BoxDecoration(
      border: Border.all(color: on ? Midnight.action : Midnight.line),
    ),
    child: Text(
      label,
      style: MidnightType.label.copyWith(
        color: on ? Midnight.action : Midnight.ink,
        fontWeight: on ? FontWeight.w600 : FontWeight.w500,
      ),
    ),
  );
}
