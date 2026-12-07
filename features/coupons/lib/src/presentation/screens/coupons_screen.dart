import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../coupons_config.dart';
import '../../domain/entities/coupon.dart';
import '../cubit/coupons_cubit.dart';

/// The coupons screen (design restaurant/ro2: الكوبونات والعروض): active
/// coupon cards with a code panel and استخدام, a faded منتهية section,
/// and the "قريب من كوبون جديد!" progress card. Arabic-first RTL, pure
/// UI (rule 12).
/// Western digits -> Arabic-Indic, matching the design's counters.
String _arabicDigits(int value) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return value.toString().split('').map((c) {
    final i = '0123456789'.indexOf(c);
    return i < 0 ? c : digits[i];
  }).join();
}

class CouponsScreen extends StatelessWidget {
  const CouponsScreen({super.key, required this.config});

  final CouponsConfig config;

  @override
  Widget build(BuildContext context) {
    final tint = MidnightTint.app;
    return MidnightScaffold(
      tint: tint,
      child: BlocBuilder<CouponsCubit, CouponsState>(
        builder: (context, state) {
          Widget body;
          if (state.status == CouponsStatus.loading) {
            body = const Center(child: CircularProgressIndicator());
          } else {
            final cubit = context.read<CouponsCubit>();
            final heading = TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Midnight.ink,
            );
            body = ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                Text(
                  'صالحة للاستخدام (${_arabicDigits(state.active.length)})',
                  style: heading,
                ),
                const SizedBox(height: 10),
                for (final coupon in state.active)
                  _CouponCard(
                    coupon: coupon,
                    onUse: () => cubit.use(coupon.code),
                  ),
                if (state.expired.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    'منتهية',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: Midnight.muted,
                    ),
                  ),
                  const SizedBox(height: 10),
                  for (final coupon in state.expired)
                    _CouponCard(coupon: coupon),
                ],
                if (config.progressVisible && state.progress != null)
                  _ProgressCard(progress: state.progress!),
                if (state.status == CouponsStatus.failure &&
                    state.errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      state.errorMessage!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        color: SemanticColors.danger,
                      ),
                    ),
                  ),
              ],
            );
          }
          return Column(
            children: [
              const MidnightAppBar(title: 'الكوبونات والعروض'),
              Expanded(child: body),
            ],
          );
        },
      ),
    );
  }
}

class _CouponCard extends StatelessWidget {
  const _CouponCard({required this.coupon, this.onUse});

  final Coupon coupon;
  final VoidCallback? onUse;

  @override
  Widget build(BuildContext context) {
    final off = !coupon.isActive;
    return Opacity(
      opacity: off ? .5 : 1,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Midnight.glass,
          borderRadius: BorderRadius.circular(2),
          border: Border.all(color: Midnight.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        coupon.title,
                        style: TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w900,
                          color: Midnight.ink,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        coupon.terms,
                        style: TextStyle(fontSize: 10, color: Midnight.muted),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        coupon.validityLabel,
                        style: TextStyle(fontSize: 9.5, color: Midnight.muted),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: off ? Midnight.glass2 : Midnight.accent,
                        borderRadius: BorderRadius.circular(2),
                      ),
                      child: Text(
                        coupon.code,
                        textDirection: TextDirection.ltr,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: off ? Midnight.muted : Midnight.bg,
                        ),
                      ),
                    ),
                    if (!off && onUse != null) ...[
                      const SizedBox(height: 7),
                      GestureDetector(
                        key: Key('coupons.use.${coupon.code}'),
                        onTap: onUse,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(2),
                            border: Border.all(color: Midnight.line),
                          ),
                          child: Text(
                            'استخدام',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: Midnight.accent,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.progress});

  final CouponProgress progress;

  @override
  Widget build(BuildContext context) {
    // Progress toward a coupon is emphasis, not a status: it wears the accent.
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Midnight.accent.withValues(alpha: .05),
        borderRadius: BorderRadius.circular(2),
        border: Border.all(color: Midnight.accent.withValues(alpha: .30)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'قريب من كوبون جديد!',
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w900,
              color: Midnight.ink,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'اطلب ${_arabicDigits(progress.ordersRemaining)} ${progress.ordersRemaining == 1 ? 'مرة' : 'مرات'} كمان واكسب ${progress.rewardTitle}',
            style: TextStyle(fontSize: 10.5, color: Midnight.label),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              key: const Key('coupons.progress'),
              value: progress.fraction,
              minHeight: 6,
              backgroundColor: Midnight.glass2,
              valueColor: AlwaysStoppedAnimation(Midnight.accent),
            ),
          ),
        ],
      ),
    );
  }
}
