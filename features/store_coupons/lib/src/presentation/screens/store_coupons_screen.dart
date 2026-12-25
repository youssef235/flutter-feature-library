import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_coupon.dart';
import '../cubit/store_coupons_cubit.dart';
import '../../store_coupons_strings.dart';

/// The so2 coupons screen: the متاحة ليك cards with code chips and
/// استخدام buttons, then the استخدمتها قبل كده history cards.
class StoreCouponsScreen extends StatelessWidget {
  const StoreCouponsScreen({
    super.key,
    required this.userId,
    this.historyEnabled = true,
    this.strings,
  });

  final String userId;

  /// Null reads the app's own language at build time.
  final StoreCouponsStrings? strings;

  /// Mirrors StoreCouponsConfig.historyEnabled (rule 9).
  final bool historyEnabled;

  @override
  Widget build(BuildContext context) {
    final s = strings ?? StoreCouponsStrings.forAppLanguage;
    return BlocBuilder<StoreCouponsCubit, StoreCouponsState>(
      builder: (context, state) {
        Widget body;
        if (state.status == StoreCouponsStatus.loading ||
            state.status == StoreCouponsStatus.idle) {
          body = const Center(child: CircularProgressIndicator());
        } else if (state.status == StoreCouponsStatus.failure) {
          body = ErrorRetry(
            message: state.errorMessage ?? s.error,
            onRetry: context.read<StoreCouponsCubit>().retry,
          );
        } else {
          final cubit = context.read<StoreCouponsCubit>();
          final heading = MidnightType.section.copyWith(color: Midnight.ink);
          body = ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              Text(s.availableHeading, style: heading),
              const SizedBox(height: 10),
              if (state.available.isEmpty)
                Padding(
                  padding: EdgeInsets.all(16),
                  child: Center(
                    child: Text(
                      s.emptyAvailable,
                      style: MidnightType.body.copyWith(color: Midnight.muted),
                    ),
                  ),
                )
              else
                for (final coupon in state.available)
                  _CouponCard(
                    s: s,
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
                      color: SemanticColors.danger,
                    ),
                  ),
                ),
              if (historyEnabled && state.history.isNotEmpty) ...[
                const SizedBox(height: 18),
                Text(s.usedHeading, style: heading),
                const SizedBox(height: 10),
                for (final coupon in state.history)
                  _CouponCard(coupon: coupon, s: s),
              ],
            ],
          );
        }
        return MidnightScaffold(
          tint: MidnightTint.app,
          child: Column(
            children: [
              MidnightAppBar(title: s.title),
              Expanded(child: body),
            ],
          ),
        );
      },
    );
  }
}

/// One coupon: the value block on the start side, the terms and the code
/// chip beside it, and a square action closed by a hairline. No radius, no
/// gradient, no violet fill — the Atelier language.
class _CouponCard extends StatelessWidget {
  const _CouponCard({
    required this.coupon,
    required this.s,
    this.using = false,
    this.onUse,
  });

  final StoreCoupon coupon;
  final StoreCouponsStrings s;
  final bool using;
  final VoidCallback? onUse;

  /// "٣٠٪ خصم" -> ("٣٠٪", "خصم"); "شحن مجاني" -> ("شحن", "مجاني").
  ///
  /// The split reads the coupon's own title, which the owner writes in the
  /// dashboard, so it follows the words in that title rather than the app's
  /// language.
  (String, String) get _split {
    final parts = coupon.title.split(' ');
    if (parts.length < 2) return (coupon.title, '');
    if (parts.first == 'شحن') return ('شحن', parts.sublist(1).join(' '));
    return (parts.sublist(0, parts.length - 1).join(' '), parts.last);
  }

  /// «٣٠٪» inside an Arabic row reads mirrored, so the value keeps its own
  /// left-to-right order: the percent stays on the right of the number.
  Widget _valueText(String value) {
    final text = Text(
      value,
      style: MidnightType.bodyStrong.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: Midnight.action,
      ),
    );
    return value.contains('٪')
        ? Directionality(textDirection: TextDirection.ltr, child: text)
        : text;
  }

  @override
  Widget build(BuildContext context) {
    final active = coupon.state == StoreCouponState.active;
    // The owner writes the coupon's title; only its digits follow the app.
    final (big, small) = switch (_split) {
      (final a, final b) => (AppMoney.serverText(a), AppMoney.serverText(b)),
    };
    final headline = coupon.headline.isNotEmpty
        ? coupon.headline
        : coupon.validityLabel;
    return Opacity(
      opacity: active ? 1 : .55,
      child: Container(
        margin: const EdgeInsets.only(bottom: MidnightSpace.x3),
        decoration: BoxDecoration(
          color: Midnight.bg,
          border: Border.all(color: Midnight.line),
        ),
        child: IntrinsicHeight(
          child: Row(
            children: [
              Container(
                width: 92,
                padding: const EdgeInsets.symmetric(vertical: MidnightSpace.x3),
                decoration: BoxDecoration(
                  border: BorderDirectional(
                    end: BorderSide(color: Midnight.line),
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _valueText(big),
                    if (small.isNotEmpty) ...[
                      const SizedBox(height: MidnightSpace.x1),
                      Text(
                        small,
                        style: MidnightType.micro.copyWith(
                          color: Midnight.muted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(MidnightSpace.x3),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        headline,
                        style: MidnightType.bodyStrong.copyWith(
                          color: Midnight.ink,
                        ),
                      ),
                      const SizedBox(height: MidnightSpace.x1 + 2),
                      Text(
                        AppMoney.serverText(coupon.terms),
                        style: MidnightType.micro.copyWith(
                          color: Midnight.muted,
                          height: 1.7,
                        ),
                      ),
                      const SizedBox(height: MidnightSpace.x3),
                      Row(
                        children: [
                          // A long code gives way instead of pushing the button
                          // out of the card: the row never overflows, the code
                          // ellipsises.
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: MidnightSpace.x2,
                                vertical: MidnightSpace.x1,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(color: Midnight.line),
                              ),
                              child: Text(
                                coupon.code,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: MidnightType.micro.copyWith(
                                  color: Midnight.ink,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const Spacer(),
                          if (active)
                            using
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : GestureDetector(
                                    onTap: onUse,
                                    behavior: HitTestBehavior.opaque,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 14,
                                        vertical: 7,
                                      ),
                                      color: Midnight.action,
                                      child: Text(
                                        s.use,
                                        style: MidnightType.label.copyWith(
                                          color: Midnight.bg,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  )
                          else
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 7,
                              ),
                              decoration: BoxDecoration(
                                border: Border.all(color: Midnight.line),
                              ),
                              child: Text(
                                coupon.state.label,
                                style: MidnightType.label.copyWith(
                                  color: Midnight.muted,
                                  fontWeight: FontWeight.w600,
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
