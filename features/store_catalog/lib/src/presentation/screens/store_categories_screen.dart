import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_product.dart';
import '../cubit/store_catalog_cubit.dart';
import '../widgets/store_format.dart';
import '../widgets/store_grid.dart';
import 'store_listing_screen.dart';

/// The categories directory (design s2): الأقسام, the season-offer strip,
/// and one row per department with its product count.
class StoreCategoriesScreen extends StatelessWidget {
  const StoreCategoriesScreen({super.key});

  void _open(BuildContext context, StoreCategory category) {
    final cubit = context.read<StoreCatalogCubit>();
    cubit.openCategory(category);
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            BlocProvider.value(value: cubit, child: const StoreListingScreen()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MidnightScaffold(
      tint: MidnightTint.violet,
      child: Column(
        children: [
          const MidnightAppBar(title: 'الأقسام'),
          Expanded(
            child: BlocBuilder<StoreCatalogCubit, StoreCatalogState>(
              builder: (context, state) {
                final home = state.home;
                if (home == null) {
                  return const Center(child: CircularProgressIndicator());
                }
                final width = MediaQuery.sizeOf(context).width;
                final columns = storeGridColumns(width);
                final inset = AppFrameInsets.forWidth(width, maxWidth: 1120);
                return ListView(
                  padding: EdgeInsets.fromLTRB(inset, 4, inset, 24),
                  children: [
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topRight,
                          end: Alignment.bottomLeft,
                          colors: [
                            MidnightTint.violet.acc.withValues(alpha: 0.349),
                            Color(0x1F8B5CF6),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          color: MidnightTint.violet.acc.withValues(
                            alpha: 0.302,
                          ),
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'تخفيضات نهاية الموسم',
                                  style: TextStyle(
                                    color: Midnight.ink,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'لحد ٥٠٪ على ٢٤٠ منتج',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    color: Midnight.label,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              gradient: MidnightTint.violet.gradient,
                              borderRadius: BorderRadius.circular(11),
                            ),
                            child: Text(
                              'تسوّق',
                              style: TextStyle(
                                color: MidnightTint.violet.ink,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    GridView.count(
                      crossAxisCount: columns,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: .8,
                      children: [
                        for (final c in home.categories)
                          GlassCard(
                            radius: 20,
                            onTap: () => _open(context, c),
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  height: 96,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    gradient: RadialGradient(
                                      radius: 1.0,
                                      colors: [
                                        MidnightTint.violet.acc.withValues(
                                          alpha: 0.26,
                                        ),
                                        MidnightTint.violet.acc.withValues(
                                          alpha: 0.06,
                                        ),
                                      ],
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: ContentImage(
                                    imageUrl: c.imageUrl,
                                    iconKey: c.iconKey,
                                    iconSize: 44,
                                    color: _violet,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                Text(
                                  c.name,
                                  style: TextStyle(
                                    color: Midnight.ink,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  c.subtitle,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11.5,
                                    color: Midnight.muted,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  '${formatCount(c.productCount)} منتج',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: _violet,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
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
