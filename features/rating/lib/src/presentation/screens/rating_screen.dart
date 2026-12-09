import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '../../domain/entities/order_rating.dart';
import '../../rating_config.dart';
import '../cubit/rating_cubit.dart';
import '../cubit/rating_state.dart';


String _ar(String v) {
  const d = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return v.split('').map((c) {
    final i = '0123456789'.indexOf(c);
    return i < 0 ? c : d[i];
  }).join();
}

/// The rating screen (design restaurant/r13): food stars, quick tags,
/// optional note, courier rating with tip presets, submit + skip.
/// Arabic-first RTL, pure UI (rule 12).
class RatingScreen extends StatelessWidget {
  const RatingScreen({super.key, required this.config, required this.onSkip});

  final RatingConfig config;

  /// "تخطي" — the host navigates away.
  final VoidCallback onSkip;

  Widget _chip(
    String label,
    bool selected,
    VoidCallback? onTap,
    Key key, {
    double h = 14,
  }) {
    return GestureDetector(
      key: key,
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: h, vertical: 13),
        decoration: BoxDecoration(
          color: selected ? Midnight.action : null,
          borderRadius: BorderRadius.circular(2),
          border: Border.all(
            color: selected ? Midnight.action : Midnight.line,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11.5,
            fontWeight: FontWeight.w600,
            color: selected ? Midnight.bg : Midnight.ink,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tint = MidnightTint.app;
    return BlocBuilder<RatingCubit, RatingState>(
      builder: (context, state) {
        final ratingContext = state.context;
        final cubit = context.read<RatingCubit>();
        Widget body;
        if (ratingContext == null) {
          // No order picked yet. A bare line of grey text read as a blank
          // screen, so the state says what it is and how to get out of it.
          body = Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(2),
                      border: Border.all(color: Midnight.line),
                    ),
                    child: Icon(
                      Icons.star_rate_outlined,
                      size: 30,
                      color: Midnight.muted,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'مفيش طلب مختار للتقييم',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Midnight.ink,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'افتح التقييم من طلب مستلَم عشان تقيّمه.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: Midnight.muted,
                    ),
                  ),
                ],
              ),
            ),
          );
        } else if (state.status == RatingStatus.submitted) {
          body = Center(
            child: Text(
              'شكرًا على تقييمك!',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Midnight.ink,
              ),
            ),
          );
        } else {
          body = ListView(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
            children: [
              Center(
                child: Container(
                  width: 64,
                  height: 64,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(2),
                    border: Border.all(color: Midnight.line),
                  ),
                  child: Icon(
                    Icons.lunch_dining,
                    size: 30,
                    color: Midnight.ink,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'عجبك الطلب من ${ratingContext.restaurantName}؟',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w900,
                  color: Midnight.ink,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'طلب ${ratingContext.orderNumberLabel} — ${ratingContext.deliveredLabel}',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10.5, color: Midnight.muted),
              ),
              const SizedBox(height: 14),
              _StarRow(
                keyPrefix: 'rating.food',
                selected: state.foodRating,
                size: 38,
                onSelected: cubit.setFoodRating,
              ),
              const SizedBox(height: 14),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final tag in OrderRating.allowedTags)
                    _chip(
                      tag,
                      state.tags.contains(tag),
                      () => cubit.toggleTag(tag),
                      Key('rating.tag.$tag'),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                key: const Key('rating.note'),
                onChanged: cubit.setNote,
                minLines: 3,
                maxLines: 4,
                style: TextStyle(fontSize: 12, color: Midnight.ink),
                decoration: InputDecoration(
                  hintText: 'اكتب ملاحظتك (اختياري)...',
                  hintStyle: TextStyle(fontSize: 11, color: Midnight.muted),
                  filled: true,
                  fillColor: Midnight.glass,
                  contentPadding: const EdgeInsets.all(16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(2),
                    borderSide: BorderSide(color: Midnight.line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(2),
                    borderSide: BorderSide(color: Midnight.line),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(2),
                    borderSide: BorderSide(color: Midnight.action),
                  ),
                ),
              ),
              if (ratingContext.courierName != null) ...[
                const SizedBox(height: 20),
                Center(
                  child: Text(
                    'تقييم الطيار',
                    style: TextStyle(fontSize: 11, color: Midnight.muted),
                  ),
                ),
                const SizedBox(height: 12),
                GlassCard(
                  radius: 2,
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(2),
                          border: Border.all(color: Midnight.line),
                        ),
                        child: Icon(Icons.person, color: Midnight.ink),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'م ${ratingContext.courierName}',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w800,
                                color: Midnight.ink,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'وصّل طلبك في ${_ar('${ratingContext.deliveryMinutes}')} دقيقة',
                              style: TextStyle(
                                fontSize: 10,
                                color: Midnight.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      _StarRow(
                        keyPrefix: 'rating.courier',
                        selected: state.courierRating,
                        size: 20,
                        onSelected: cubit.setCourierRating,
                      ),
                    ],
                  ),
                ),
                if (config.courierTipEnabled) ...[
                  const SizedBox(height: 16),
                  Text(
                    'إكرامية للطيار (اختياري)',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w800,
                      color: Midnight.ink,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      for (final tip in OrderRating.tipPresets)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsetsDirectional.only(end: 8),
                            child: _tip(
                              '${_ar('${tip.toInt()}')} ج.م',
                              state.tipAmount == tip,
                              () => cubit.setTip(tip),
                              Key('rating.tip.${tip.toInt()}'),
                            ),
                          ),
                        ),
                      Expanded(
                        child: _tip(
                          'مبلغ آخر',
                          false,
                          null,
                          const Key('rating.tip.other'),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ],
          );
        }
        final canSend =
            ratingContext != null && state.status != RatingStatus.submitted;
        return MidnightScaffold(
          tint: tint,
          bottom: !canSend
              ? null
              : Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                  child: PrimaryButton(
                    key: const Key('rating.submit'),
                    label: 'إرسال التقييم',
                    loading: state.status == RatingStatus.submitting,
                    onPressed: state.canSubmit ? cubit.submit : null,
                  ),
                ),
          child: Column(
            children: [
              MidnightAppBar(
                title: 'تقييم الطلب',
                trailing: GestureDetector(
                  key: const Key('rating.skip'),
                  onTap: onSkip,
                  child: Text(
                    'تخطي',
                    style: TextStyle(fontSize: 11, color: Midnight.muted),
                  ),
                ),
              ),
              Expanded(child: body),
            ],
          ),
        );
      },
    );
  }

  Widget _tip(String label, bool selected, VoidCallback? onTap, Key key) {
    return GestureDetector(
      key: key,
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 15),
        decoration: BoxDecoration(
          color: selected ? Midnight.action : null,
          borderRadius: BorderRadius.circular(2),
          border: Border.all(
            color: selected ? Midnight.action : Midnight.line,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: selected ? Midnight.bg : Midnight.ink,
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
    required this.size,
  });

  final String keyPrefix;
  final int selected;
  final double size;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var star = 5; star >= 1; star--)
          Semantics(
            // A screen reader (and the harness) needs a name per star: five
            // unlabelled icons are five buttons nobody can pick.
            label: star == 5 ? '٥ نجوم' : 'نجمة ${_arabicDigits(star)}',
            button: true,
            selected: star == selected,
            child: GestureDetector(
              key: Key('$keyPrefix.$star'),
              onTap: () => onSelected(star),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: size > 30 ? 6 : 2),
                child: Icon(
                  star <= selected ? Icons.star : Icons.star_border,
                  size: size,
                  color: star <= selected ? Midnight.action : Midnight.muted,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Western digits -> Arabic-Indic, the way this screen numbers things.
String _arabicDigits(int value) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return value.toString().split('').map((c) {
    final i = '0123456789'.indexOf(c);
    return i < 0 ? c : digits[i];
  }).join();
}
