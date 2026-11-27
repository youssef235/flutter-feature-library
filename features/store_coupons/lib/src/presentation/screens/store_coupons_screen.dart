import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_coupon.dart';
import '../cubit/store_coupons_cubit.dart';

/// The so2 coupons screen: the متاحة ليك cards with code chips and
/// استخدام buttons, then the استخدمتها قبل كده history cards.
class StoreCouponsScreen extends StatelessWidget {
  const StoreCouponsScreen({
    super.key,
    required this.userId,
    this.historyEnabled = true,
  });

  final String userId;

  /// Mirrors StoreCouponsConfig.historyEnabled (rule 9).
  final bool historyEnabled;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StoreCouponsCubit, StoreCouponsState>(
      builder: (context, state) {
        Widget body;
        if (state.status == StoreCouponsStatus.loading ||
            state.status == StoreCouponsStatus.idle) {
          body = const Center(child: CircularProgressIndicator());
        } else if (state.status == StoreCouponsStatus.failure) {
          body = Center(
            child: Text(
              state.errorMessage ?? 'حصل خطأ',
              style: TextStyle(color: Midnight.muted),
            ),
          );
        } else {
          final cubit = context.read<StoreCouponsCubit>();
          final heading = TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w800,
            color: Midnight.ink,
          );
          body = ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              Text('متاحة ليك', style: heading),
              const SizedBox(height: 10),
              if (state.available.isEmpty)
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: Text(
                      'مفيش كوبونات متاحة دلوقتي',
                      style: TextStyle(color: Midnight.muted),
                    ),
                  ),
                )
              else
                for (final coupon in state.available)
                  _CouponCard(
                    coupon: coupon,
                    using: state.usingCode == coupon.code,
                    onUse: () => cubit.use(userId, coupon.code),
                  ),
              if (state.errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    state.errorMessage!,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFFF87171),
                    ),
                  ),
                ),
              if (historyEnabled && state.history.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text('اتستخدمتها قبل كده', style: heading),
                const SizedBox(height: 10),
                for (final coupon in state.history) _CouponCard(coupon: coupon),
              ],
            ],
          );
        }
        return MidnightScaffold(
          tint: MidnightTint.violet,
          child: Column(
            children: [
              const MidnightAppBar(title: 'الكوبونات'),
              Expanded(child: body),
            ],
          ),
        );
      },
    );
  }
}

Color get _violet => MidnightTint.violet.acc;

class _CouponCard extends StatelessWidget {
  const _CouponCard({required this.coupon, this.using = false, this.onUse});

  final StoreCoupon coupon;
  final bool using;
  final VoidCallback? onUse;

  /// "٣٠٪ خصم" -> ("٣٠٪", "خصم"); "شحن مجاني" -> ("شحن", "مجاني").
  (String, String) get _value {
    final parts = coupon.title.split(' ');
    if (parts.length < 2) return (coupon.title, '');
    if (parts.first == 'شحن') return ('شحن', parts.sublist(1).join(' '));
    return (parts.sublist(0, parts.length - 1).join(' '), parts.last);
  }

  @override
  Widget build(BuildContext context) {
    final active = coupon.state == StoreCouponState.active;
    final (big, small) = _value;
    final headline = coupon.headline.isNotEmpty
        ? coupon.headline
        : coupon.validityLabel;
    return Opacity(
      opacity: active ? 1 : .5,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Midnight.glass,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Midnight.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(
                width: 92,
                decoration: BoxDecoration(
                  color: MidnightTint.violet.acc.withValues(alpha: 0.078),
                  border: BorderDirectional(
                    end: BorderSide(color: Midnight.line),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      big,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: _violet,
                      ),
                    ),
                    if (small.isNotEmpty)
                      Text(
                        small,
                        style: TextStyle(fontSize: 10, color: Midnight.muted),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        headline,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: Midnight.ink,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        coupon.terms,
                        style: TextStyle(fontSize: 10, color: Midnight.muted),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: MidnightTint.violet.acc.withValues(
                                      alpha: 0.400,
                                    ),
                                  ),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  coupon.code,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: _violet,
                                    letterSpacing: .3,
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (active)
                            using
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : GestureDetector(
                                    onTap: onUse,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 9,
                                      ),
                                      decoration: BoxDecoration(
                                        gradient: MidnightTint.violet.gradient,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(
                                        'استخدام',
                                        style: TextStyle(
                                          fontSize: 11.5,
                                          fontWeight: FontWeight.w800,
                                          color: MidnightTint.violet.ink,
                                        ),
                                      ),
                                    ),
                                  )
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: Midnight.glass2,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                coupon.state.arabicLabel,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: Midnight.muted,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
