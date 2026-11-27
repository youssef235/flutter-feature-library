import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_review.dart';
import '../cubit/store_reviews_cubit.dart';
import '../widgets/store_format.dart';

/// The s13 reviews screen: the overview block (average, stars, count,
/// distribution), the filter tabs + مقاس chip, the review cards and the
/// اكتب تقييمك button.
class StoreReviewsScreen extends StatelessWidget {
  const StoreReviewsScreen({super.key, this.productSizes = const ['٤٢']});

  /// The مقاس chips offered as filters (design s13 shows مقاس ٤٢).
  final List<String> productSizes;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StoreReviewsCubit, StoreReviewsState>(
      builder: (context, state) {
        final cubit = context.read<StoreReviewsCubit>();
        Widget body;
        if (state.status == StoreReviewsStatus.loading ||
            state.status == StoreReviewsStatus.idle) {
          body = const Center(child: CircularProgressIndicator());
        } else if (state.status == StoreReviewsStatus.failure) {
          body = Center(
            child: Text(
              state.errorMessage ?? 'حصل خطأ',
              style: TextStyle(color: Midnight.muted),
            ),
          );
        } else {
          body = ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              if (state.summary != null) _Overview(summary: state.summary!),
              const SizedBox(height: 14),
              SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final filter in StoreReviewFilter.values)
                      _Chip(
                        label: filter.arabicLabel,
                        selected: state.filter == filter,
                        onTap: () => cubit.selectFilter(filter),
                      ),
                    for (final size in productSizes)
                      _Chip(
                        label: 'مقاس $size',
                        selected: state.sizeLabel == size,
                        onTap: () => cubit.toggleSize(size),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              if (state.reviews.isEmpty)
                Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      'مفيش تقييمات مطابقة',
                      style: TextStyle(color: Midnight.muted),
                    ),
                  ),
                )
              else
                for (var i = 0; i < state.reviews.length; i++)
                  _ReviewCard(review: state.reviews[i], index: i),
            ],
          );
        }
        return MidnightScaffold(
          tint: MidnightTint.violet,
          bottom: Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
            child: GradientButton(
              tint: MidnightTint.violet,
              label: 'اكتب تقييمك',
              onPressed: cubit.writeReview,
            ),
          ),
          child: Column(
            children: [
              const MidnightAppBar(title: 'التقييمات'),
              Expanded(child: body),
            ],
          ),
        );
      },
    );
  }
}

const Color _violet = Color(0xFFA78BFA);
const Color _gold = Color(0xFFFBBF24);

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: selected ? const Color(0x2EA78BFA) : Midnight.glass2,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? const Color(0x80A78BFA) : Midnight.line,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: selected ? Midnight.ink : Midnight.muted,
            ),
          ),
        ),
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  const _Overview({required this.summary});

  final StoreReviewSummary summary;

  @override
  Widget build(BuildContext context) {
    final averageText = arabicDigits(
      summary.average.toStringAsFixed(1),
    ).replaceAll('.', '٫');
    return GlassCard(
      radius: 20,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          Column(
            children: [
              Text(
                averageText,
                style: TextStyle(
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  color: Midnight.ink,
                ),
              ),
              const SizedBox(height: 4),
              _Stars(stars: summary.average.round(), size: 13),
              const SizedBox(height: 4),
              Text(
                '${formatCount(summary.count)} تقييم',
                style: TextStyle(fontSize: 9.5, color: Midnight.muted),
              ),
            ],
          ),
          const SizedBox(width: 22),
          Expanded(
            child: Column(
              children: [
                for (var star = 5; star >= 1; star--)
                  _DistributionRow(
                    star: star,
                    fraction: summary.distribution[star] ?? 0.0,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DistributionRow extends StatelessWidget {
  const _DistributionRow({required this.star, required this.fraction});

  final int star;
  final double fraction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 10,
            child: Text(
              arabicDigits('$star'),
              style: TextStyle(fontSize: 9.5, color: Midnight.muted),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: fraction.clamp(0.0, 1.0),
                minHeight: 5,
                backgroundColor: Midnight.glass2,
                valueColor: const AlwaysStoppedAnimation(_violet),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review, required this.index});

  final StoreReview review;
  final int index;

  static const _avatars = [
    [Color(0xFFA78BFA), Color(0xFF7C3AED)],
    [Color(0xFF22D3EE), Color(0xFF0EA5E9)],
    [Color(0xFFFB923C), Color(0xFFF43F5E)],
    [Color(0xFF34D399), Color(0xFF059669)],
  ];

  @override
  Widget build(BuildContext context) {
    final colors = _avatars[index % _avatars.length];
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        radius: 18,
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13),
                    gradient: LinearGradient(colors: colors),
                  ),
                  child: Text(
                    review.author.isEmpty
                        ? '؟'
                        : review.author.characters.first,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: Color(0xFF0B0F1C),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        review.author,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: Midnight.ink,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'مقاس ${review.sizeLabel} — ${review.ago}',
                        style: TextStyle(fontSize: 9.5, color: Midnight.muted),
                      ),
                    ],
                  ),
                ),
                _Stars(stars: review.stars, size: 12),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              review.text,
              style: TextStyle(
                fontSize: 12,
                height: 1.7,
                color: Midnight.label,
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  'رد المتجر',
                  style: TextStyle(fontSize: 9.5, color: Midnight.muted),
                ),
                const Spacer(),
                Text(
                  '${formatCount(review.helpfulCount)} مفيد',
                  style: const TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    color: _violet,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Stars extends StatelessWidget {
  const _Stars({required this.stars, required this.size});

  final int stars;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 1; i <= 5; i++)
          Icon(
            i <= stars ? Icons.star : Icons.star_border,
            size: size,
            color: _gold,
          ),
      ],
    );
  }
}
