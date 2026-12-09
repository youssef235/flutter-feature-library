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
///
/// The numbers are the reference's own: a 13/900 title with its tag, 10 and 9
/// for the two muted lines, an 88-wide code panel on the seam, a 4-high bar.
/// Western digits -> Arabic-Indic, matching the design's counters.
String _arabicDigits(int value) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return value.toString().split('').map((c) {
    final i = '0123456789'.indexOf(c);
    return i < 0 ? c : digits[i];
  }).join();
}

/// The reference's two muted lines: the terms, then the validity under them.
final _termsStyle = TextStyle(
  fontFamily: MidnightType.textFamily,
  fontSize: 11,
  height: 15 / 10,
  fontWeight: FontWeight.w400,
);

final _validityStyle = TextStyle(
  fontFamily: MidnightType.textFamily,
  fontSize: 11,
  height: 13 / 9,
  fontWeight: FontWeight.w400,
);

/// A section heading on this screen: 12.5/800, per the reference.
final _headingStyle = TextStyle(
  fontFamily: MidnightType.textFamily,
  fontSize: 12.5,
  height: 18 / 12.5,
  fontWeight: FontWeight.w800,
);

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
            body = ListView(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              children: [
                Text(
                  'صالحة للاستخدام (${_arabicDigits(state.active.length)})',
                  style: _headingStyle.copyWith(color: Midnight.ink),
                ),
                const SizedBox(height: 9),
                for (final coupon in state.active)
                  _CouponCard(
                    coupon: coupon,
                    onUse: () => cubit.use(coupon.code),
                  ),
                if (state.expired.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'منتهية',
                    style: _headingStyle.copyWith(color: Midnight.muted),
                  ),
                  const SizedBox(height: 9),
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
      opacity: off ? .55 : 1,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          color: Midnight.glass,
          borderRadius: BorderRadius.circular(MidnightAppRadius.card),
          border: Border.all(color: Midnight.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: IntrinsicHeight(
          child: Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          if (!off) ...[
                            Icon(
                              Icons.local_offer_outlined,
                              size: 13,
                              color: Midnight.brandText,
                            ),
                            const SizedBox(width: 7),
                          ],
                          Expanded(
                            child: Text(
                              coupon.title,
                              style: TextStyle(
                                fontFamily: MidnightType.textFamily,
                                fontSize: 13,
                                height: 18 / 13,
                                fontWeight: FontWeight.w900,
                                color: Midnight.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        coupon.terms,
                        style: _termsStyle.copyWith(color: Midnight.muted),
                      ),
                      if (!off) ...[
                        const SizedBox(height: 6),
                        Text(
                          coupon.validityLabel,
                          style: _validityStyle.copyWith(
                            color: Midnight.muted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              // The code panel on the seam: the reference's 88 wide strip,
              // with the notch the two halves meet at.
              SizedBox(
                width: 88,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: off ? Midnight.glass2 : Midnight.brand,
                          border: Border(
                            right: BorderSide(color: Midnight.line),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                coupon.code,
                                textDirection: TextDirection.ltr,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: MidnightType.textFamily,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w900,
                                  color: off
                                      ? Midnight.muted
                                      : Midnight.brandInk,
                                ),
                              ),
                              if (!off && onUse != null) ...[
                                const SizedBox(height: 5),
                                GestureDetector(
                                  key: Key('coupons.use.${coupon.code}'),
                                  onTap: onUse,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 9,
                                      vertical: 3.5,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0x40000000),
                                      borderRadius: BorderRadius.circular(7),
                                    ),
                                    child: Text(
                                      'استخدام',
                                      style: TextStyle(
                                        fontFamily: MidnightType.textFamily,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w800,
                                        color: Midnight.brandInk,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ),
                    // The notch sits half over the seam, in the page colour.
                    Positioned(
                      right: -7,
                      top: 0,
                      bottom: 0,
                      child: Center(
                        child: Container(
                          width: 14,
                          height: 14,
                          decoration: BoxDecoration(
                            color: Midnight.bg,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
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

  /// The reference's green: the bar and the card's hairline.
  static const Color _green = Color(0xFF4ADE80);
  static const Color _greenDeep = Color(0xFF22C55E);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
      decoration: BoxDecoration(
        color: Midnight.glass,
        borderRadius: BorderRadius.circular(MidnightAppRadius.card),
        border: Border.all(color: _green.withValues(alpha: .35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'قريب من كوبون جديد!',
            style: TextStyle(
              fontFamily: MidnightType.textFamily,
              fontSize: 12,
              height: 17 / 12,
              fontWeight: FontWeight.w900,
              color: Midnight.ink,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'اطلب ${_arabicDigits(progress.ordersRemaining)} ${progress.ordersRemaining == 1 ? 'مرة' : 'مرات'} كمان واكسب ${progress.rewardTitle}',
            style: _termsStyle.copyWith(color: Midnight.muted),
          ),
          const SizedBox(height: 8),
          // The reference's bar: 4 high, a light track, light green running
          // into deep green for what has been earned.
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: SizedBox(
              key: const Key('coupons.progress'),
              height: 4,
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: ColoredBox(color: Color(0x17FFFFFF)),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FractionallySizedBox(
                      widthFactor: progress.fraction.clamp(0.0, 1.0),
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [_green, _greenDeep],
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
