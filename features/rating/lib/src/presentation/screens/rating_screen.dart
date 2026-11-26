import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/order_rating.dart';
import '../../rating_config.dart';
import '../cubit/rating_cubit.dart';
import '../cubit/rating_state.dart';

/// The rating screen (design restaurant/r13): food stars, quick tags,
/// optional note, courier rating with tip presets, submit + skip.
/// Arabic-first RTL, pure UI (rule 12).
class RatingScreen extends StatelessWidget {
  const RatingScreen({super.key, required this.config, required this.onSkip});

  final RatingConfig config;

  /// "تخطي" — the host navigates away.
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('تقييم الطلب'),
          centerTitle: true,
          actions: [
            TextButton(
                key: const Key('rating.skip'),
                onPressed: onSkip,
                child: const Text('تخطي')),
          ],
        ),
        body: SafeArea(
          child: BlocBuilder<RatingCubit, RatingState>(
            builder: (context, state) {
              final ratingContext = state.context;
              if (ratingContext == null) {
                return const Center(child: Text('اختار طلب للتقييم'));
              }
              if (state.status == RatingStatus.submitted) {
                return const Center(child: Text('شكرًا على تقييمك!'));
              }
              final cubit = context.read<RatingCubit>();
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text('عجبك الطلب من ${ratingContext.restaurantName}؟',
                      style: Theme.of(context).textTheme.titleMedium),
                  Text(
                      'طلب ${ratingContext.orderNumberLabel} — ${ratingContext.deliveredLabel}',
                      style: Theme.of(context).textTheme.bodySmall),
                  const SizedBox(height: 12),
                  _StarRow(
                    keyPrefix: 'rating.food',
                    selected: state.foodRating,
                    onSelected: cubit.setFoodRating,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final tag in OrderRating.allowedTags)
                        FilterChip(
                          key: Key('rating.tag.$tag'),
                          label: Text(tag),
                          selected: state.tags.contains(tag),
                          onSelected: (_) => cubit.toggleTag(tag),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    key: const Key('rating.note'),
                    onChanged: cubit.setNote,
                    decoration: const InputDecoration(
                        hintText: 'اكتب ملاحظتك (اختياري)...'),
                  ),
                  if (ratingContext.courierName != null) ...[
                    const SizedBox(height: 24),
                    Text('تقييم الطيار',
                        style: Theme.of(context).textTheme.titleSmall),
                    Text(
                        'م ${ratingContext.courierName} وصّل طلبك في ${ratingContext.deliveryMinutes} دقيقة',
                        style: Theme.of(context).textTheme.bodyMedium),
                    _StarRow(
                      keyPrefix: 'rating.courier',
                      selected: state.courierRating,
                      onSelected: cubit.setCourierRating,
                    ),
                    if (config.courierTipEnabled) ...[
                      const SizedBox(height: 8),
                      Text('إكرامية للطيار (اختياري)',
                          style: Theme.of(context).textTheme.bodySmall),
                      Wrap(
                        spacing: 8,
                        children: [
                          for (final tip in OrderRating.tipPresets)
                            ChoiceChip(
                              key: Key('rating.tip.${tip.toInt()}'),
                              label: Text('${tip.toInt()} ج'),
                              selected: state.tipAmount == tip,
                              onSelected: (_) => cubit.setTip(tip),
                            ),
                          const ChoiceChip(
                            key: Key('rating.tip.other'),
                            label: Text('مبلغ آخر'),
                            selected: false,
                            onSelected: null,
                          ),
                        ],
                      ),
                    ],
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    key: const Key('rating.submit'),
                    onPressed: state.canSubmit &&
                            state.status != RatingStatus.submitting
                        ? cubit.submit
                        : null,
                    child: const Text('إرسال التقييم'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _StarRow extends StatelessWidget {
  const _StarRow({
    required this.keyPrefix,
    required this.selected,
    required this.onSelected,
  });

  final String keyPrefix;
  final int selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var star = 1; star <= 5; star++)
          IconButton(
            key: Key('$keyPrefix.$star'),
            icon: Icon(
                star <= selected ? Icons.star : Icons.star_border),
            onPressed: () => onSelected(star),
          ),
      ],
    );
  }
}
