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
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
            title: const Text('الكوبونات والعروض'), centerTitle: true),
        body: SafeArea(
          child: BlocBuilder<CouponsCubit, CouponsState>(
            builder: (context, state) {
              if (state.status == CouponsStatus.loading) {
                return const Center(child: CircularProgressIndicator());
              }
              final cubit = context.read<CouponsCubit>();
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text('صالحة للاستخدام (${_arabicDigits(state.active.length)})',
                      style: Theme.of(context).textTheme.titleSmall),
                  const SizedBox(height: 8),
                  for (final coupon in state.active)
                    _CouponCard(
                        coupon: coupon,
                        onUse: () => cubit.use(coupon.code)),
                  if (state.expired.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text('منتهية',
                        style:
                            Theme.of(context).textTheme.titleSmall?.copyWith(
                                color: Theme.of(context)
                                    .colorScheme
                                    .onSurfaceVariant)),
                    const SizedBox(height: 8),
                    for (final coupon in state.expired)
                      _CouponCard(coupon: coupon),
                  ],
                  if (config.progressVisible && state.progress != null)
                    _ProgressCard(progress: state.progress!),
                  if (state.status == CouponsStatus.failure &&
                      state.errorMessage != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Text(state.errorMessage!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.error)),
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

class _CouponCard extends StatelessWidget {
  const _CouponCard({required this.coupon, this.onUse});

  final Coupon coupon;
  final VoidCallback? onUse;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final off = !coupon.isActive;
    return Opacity(
      opacity: off ? 0.55 : 1,
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(coupon.title,
                          style: theme.textTheme.titleSmall),
                      const SizedBox(height: 4),
                      Text(coupon.terms,
                          style: theme.textTheme.bodySmall),
                      const SizedBox(height: 6),
                      Text(coupon.validityLabel,
                          style: theme.textTheme.labelSmall),
                    ],
                  ),
                ),
              ),
              Container(
                width: 88,
                decoration: BoxDecoration(
                  color: off
                      ? theme.colorScheme.surfaceContainerHighest
                      : theme.colorScheme.primaryContainer,
                  borderRadius: const BorderRadius.horizontal(
                      // Trailing edge in RTL: the panel sits on the left.
                      left: Radius.circular(12)),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(coupon.code,
                        style: theme.textTheme.labelLarge,
                        textDirection: TextDirection.ltr),
                    if (!off && onUse != null) ...[
                      const SizedBox(height: 6),
                      FilledButton.tonal(
                        key: Key('coupons.use.${coupon.code}'),
                        onPressed: onUse,
                        child: const Text('استخدام'),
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
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('قريب من كوبون جديد!',
                style: theme.textTheme.titleSmall),
            const SizedBox(height: 4),
            Text(
                'اطلب ${_arabicDigits(progress.ordersRemaining)} ${progress.ordersRemaining == 1 ? 'مرة' : 'مرات'} كمان واكسب ${progress.rewardTitle}',
                style: theme.textTheme.bodySmall),
            const SizedBox(height: 8),
            LinearProgressIndicator(
                key: const Key('coupons.progress'),
                value: progress.fraction),
          ],
        ),
      ),
    );
  }
}
