import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../booking_rating_config.dart';
import '../../domain/entities/review.dart';
import '../cubit/booking_rating_cubit.dart';

/// إيه رأيك في ...؟ (design b10). Pure UI (rule 12).
class BookingRatingScreen extends StatelessWidget {
  const BookingRatingScreen(
      {super.key, required this.config, required this.userId});

  final BookingRatingConfig config;
  final String userId;

  static String _tipLabel(int egp) {
    if (egp == 0) return 'لأ';
    const d = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return '${'$egp'.split('').map((c) => d[int.parse(c)]).join()} ج';
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: SafeArea(
          child: BlocBuilder<BookingRatingCubit, BookingRatingState>(
            builder: (context, state) {
              final cubit = context.read<BookingRatingCubit>();
              final t = state.target;
              if (t == null) return const SizedBox.shrink();
              if (state.status == BookingRatingStatus.done) {
                return const Center(child: Text('شكراً على تقييمك'));
              }
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(t.title,
                      style: const TextStyle(
                          fontWeight: FontWeight.w800, fontSize: 18)),
                  Text(t.subtitle,
                      style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (var i = 1; i <= 5; i++)
                        IconButton(
                          key: Key('star_$i'),
                          onPressed: () => cubit.setStars(i),
                          icon: Icon(
                              i <= state.stars ? Icons.star : Icons.star_border,
                              color: Colors.amber),
                        ),
                    ],
                  ),
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final tag in reviewTags)
                        FilterChip(
                          label: Text(tag),
                          selected: state.tags.contains(tag),
                          onSelected: (_) => cubit.toggleTag(tag),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    onChanged: cubit.setComment,
                    maxLines: 3,
                    decoration: const InputDecoration(
                        hintText: 'ضيف تعليقك (اختياري)...',
                        border: OutlineInputBorder()),
                  ),
                  if (config.tipsEnabled) ...[
                    const SizedBox(height: 12),
                    const Text('عايز تسيب بقشيش؟',
                        style: TextStyle(fontWeight: FontWeight.w700)),
                    Wrap(
                      spacing: 8,
                      children: [
                        for (final egp in tipChoices)
                          ChoiceChip(
                            label: Text(_tipLabel(egp)),
                            selected: state.tipEgp == egp,
                            onSelected: (_) => cubit.setTip(egp),
                          ),
                      ],
                    ),
                  ],
                  if (state.errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(state.errorMessage!,
                          style: const TextStyle(color: Colors.red)),
                    ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: state.status == BookingRatingStatus.submitting
                        ? null
                        : () => cubit.submit(userId),
                    child: const Text('إرسال التقييم'),
                  ),
                  TextButton(
                    onPressed: cubit.skip,
                    child: const Text('تخطي دلوقتي'),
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
