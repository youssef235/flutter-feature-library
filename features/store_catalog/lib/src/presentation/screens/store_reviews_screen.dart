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
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(centerTitle: true, title: const Text('التقييمات')),
        body: BlocBuilder<StoreReviewsCubit, StoreReviewsState>(
          builder: (context, state) {
            if (state.status == StoreReviewsStatus.loading ||
                state.status == StoreReviewsStatus.idle) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == StoreReviewsStatus.failure) {
              return Center(child: Text(state.errorMessage ?? 'حصل خطأ'));
            }
            final cubit = context.read<StoreReviewsCubit>();
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (state.summary != null)
                  _Overview(summary: state.summary!),
                const SizedBox(height: 12),
                SizedBox(
                  height: 40,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final filter in StoreReviewFilter.values)
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: ChoiceChip(
                            label: Text(filter.arabicLabel),
                            selected: state.filter == filter,
                            onSelected: (_) =>
                                cubit.selectFilter(filter),
                          ),
                        ),
                      for (final size in productSizes)
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: FilterChip(
                            label: Text('مقاس $size'),
                            selected: state.sizeLabel == size,
                            onSelected: (_) => cubit.toggleSize(size),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                if (state.reviews.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(
                        child: Text('مفيش تقييمات مطابقة')),
                  )
                else
                  for (final review in state.reviews)
                    _ReviewCard(review: review),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: cubit.writeReview,
                  icon: const Icon(Icons.rate_review_outlined),
                  label: const Text('اكتب تقييمك'),
                ),
              ],
            );
          },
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
    final averageText =
        arabicDigits(summary.average.toStringAsFixed(1))
            .replaceAll('.', '٫');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Column(
              children: [
                Text(averageText,
                    style: const TextStyle(
                        fontSize: 26, fontWeight: FontWeight.w900)),
                _Stars(stars: summary.average.round(), size: 16),
                Text('${formatCount(summary.count)} تقييم',
                    style:
                        const TextStyle(fontSize: 10, color: Colors.grey)),
              ],
            ),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                children: [
                  for (var star = 5; star >= 1; star--)
                    _DistributionRow(
                      star: star,
                      fraction:
                          summary.distribution[star] ?? 0.0,
                    ),
                ],
              ),
            ),
          ],
        ),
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
    return Row(
      children: [
        Text(arabicDigits('$star'),
            style: const TextStyle(fontSize: 10, color: Colors.grey)),
        const SizedBox(width: 6),
        Expanded(
          child: LinearProgressIndicator(
            value: fraction.clamp(0.0, 1.0),
            minHeight: 5,
          ),
        ),
      ],
    );
  }
}

class _ReviewCard extends StatelessWidget {
  const _ReviewCard({required this.review});

  final StoreReview review;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 16,
                  child: Text(review.author.isEmpty
                      ? '؟'
                      : review.author.characters.first),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(review.author,
                          style: const TextStyle(
                              fontSize: 12, fontWeight: FontWeight.w700)),
                      Text('مقاس ${review.sizeLabel} — ${review.ago}',
                          style: const TextStyle(
                              fontSize: 10, color: Colors.grey)),
                    ],
                  ),
                ),
                _Stars(stars: review.stars, size: 13),
              ],
            ),
            const SizedBox(height: 8),
            Text(review.text, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(Icons.thumb_up_alt_outlined, size: 13,
                    color: Colors.grey),
                const SizedBox(width: 4),
                Text('${formatCount(review.helpfulCount)} مفيد',
                    style:
                        const TextStyle(fontSize: 10, color: Colors.grey)),
                if (review.storeReply != null) ...[
                  const SizedBox(width: 12),
                  Text(review.storeReply!,
                      style: const TextStyle(
                          fontSize: 10, color: Colors.deepPurple)),
                ],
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
            color: Colors.amber,
          ),
      ],
    );
  }
}
