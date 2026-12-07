import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../booking_rating_config.dart';
import '../../domain/entities/review.dart';
import '../cubit/booking_rating_cubit.dart';

/// إيه رأيك في ...؟ (design b10). Pure UI (rule 12).
class BookingRatingScreen extends StatelessWidget {
  const BookingRatingScreen({
    super.key,
    required this.config,
    required this.userId,
  });

  final BookingRatingConfig config;
  final String userId;

  static String _tipLabel(int egp) {
    if (egp == 0) return 'لأ';
    const d = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return '${'$egp'.split('').map((c) => d[int.parse(c)]).join()} ج.م';
  }

  @override
  Widget build(BuildContext context) {
    return MidnightScaffold(
      tint: MidnightTint.sky,
      child: SafeArea(
        child: BlocBuilder<BookingRatingCubit, BookingRatingState>(
          builder: (context, state) {
            final cubit = context.read<BookingRatingCubit>();
            final t = state.target;
            if (t == null) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Text(
                    'اختار حجز سابق من حجوزاتي علشان تقيّمه',
                    key: const Key('rating_empty'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Midnight.ink,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              );
            }
            if (state.status == BookingRatingStatus.done) {
              return Center(
                child: Text(
                  'شكراً على تقييمك',
                  style: TextStyle(
                    color: Midnight.ink,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              );
            }
            return Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
                    children: [
                      Center(
                        child: Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: const Color(0x2438BDF8),
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Midnight.line),
                          ),
                          child: const Icon(
                            Icons.content_cut,
                            size: 30,
                            color: _sky,
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        t.title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Midnight.ink,
                          fontWeight: FontWeight.w900,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        t.subtitle,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Midnight.muted, fontSize: 10.5),
                      ),
                      const SizedBox(height: 28),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 1; i <= 5; i++)
                            GestureDetector(
                              key: Key('star_$i'),
                              onTap: () => cubit.setStars(i),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 5,
                                ),
                                child: Icon(
                                  i <= state.stars
                                      ? Icons.star_rounded
                                      : Icons.star_outline_rounded,
                                  size: 42,
                                  color: i <= state.stars
                                      ? SemanticColors.warning
                                      : const Color(0xFF4A5470),
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 26),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 9,
                        runSpacing: 9,
                        children: [
                          for (final tag in reviewTags)
                            _Chip(
                              label: tag,
                              selected: state.tags.contains(tag),
                              onTap: () => cubit.toggleTag(tag),
                            ),
                        ],
                      ),
                      const SizedBox(height: 18),
                      TextField(
                        onChanged: cubit.setComment,
                        maxLines: 3,
                        style: TextStyle(color: Midnight.ink, fontSize: 12),
                        decoration: InputDecoration(
                          hintText: 'ضيف تعليقك (اختياري)...',
                          hintStyle: TextStyle(
                            color: Midnight.muted,
                            fontSize: 11.5,
                          ),
                          filled: true,
                          fillColor: Midnight.glass,
                          contentPadding: const EdgeInsets.all(16),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(17),
                            borderSide: BorderSide(color: Midnight.line),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(17),
                            borderSide: BorderSide(color: Midnight.line),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(17),
                            borderSide: const BorderSide(color: _sky),
                          ),
                        ),
                      ),
                      if (config.tipsEnabled) ...[
                        const SizedBox(height: 14),
                        GlassCard(
                          radius: 17,
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                          child: Row(
                            children: [
                              Text(
                                'عايز تسيب بقشيش؟',
                                style: TextStyle(
                                  color: Midnight.ink,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const Spacer(),
                              for (final egp in tipChoices)
                                Padding(
                                  padding: const EdgeInsetsDirectional.only(
                                    start: 6,
                                  ),
                                  child: _Chip(
                                    label: _tipLabel(egp),
                                    selected: state.tipEgp == egp,
                                    onTap: () => cubit.setTip(egp),
                                    compact: true,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                      if (state.errorMessage != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(
                            state.errorMessage!,
                            style: const TextStyle(color: SemanticColors.danger),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: GradientButton(
                    tint: MidnightTint.sky,
                    label: 'إرسال التقييم',
                    onPressed: state.status == BookingRatingStatus.submitting
                        ? null
                        : () => cubit.submit(userId),
                  ),
                ),
                TextButton(
                  onPressed: cubit.skip,
                  child: Text(
                    'تخطي دلوقتي',
                    style: TextStyle(color: Midnight.muted, fontSize: 11),
                  ),
                ),
                const SizedBox(height: 8),
              ],
            );
          },
        ),
      ),
    );
  }
}

const Color _sky = Color(0xFF38BDF8);

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.compact = false,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 11 : 15,
        vertical: compact ? 9 : 11,
      ),
      decoration: BoxDecoration(
        gradient: selected && compact ? MidnightTint.sky.gradient : null,
        color: selected
            ? (compact ? null : const Color(0x2438BDF8))
            : Midnight.glass2,
        borderRadius: BorderRadius.circular(compact ? 11 : 12),
        border: Border.all(color: selected && !compact ? _sky : Midnight.line),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: compact ? 10.5 : 11,
          fontWeight: FontWeight.w800,
          color: selected
              ? (compact ? const Color(0xFF082F49) : _sky)
              : Midnight.label,
        ),
      ),
    ),
  );
}
