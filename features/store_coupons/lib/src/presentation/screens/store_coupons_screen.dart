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
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(centerTitle: true, title: const Text('الكوبونات')),
        body: BlocBuilder<StoreCouponsCubit, StoreCouponsState>(
          builder: (context, state) {
            if (state.status == StoreCouponsStatus.loading ||
                state.status == StoreCouponsStatus.idle) {
              return const Center(child: CircularProgressIndicator());
            }
            if (state.status == StoreCouponsStatus.failure) {
              return Center(child: Text(state.errorMessage ?? 'حصل خطأ'));
            }
            final cubit = context.read<StoreCouponsCubit>();
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text('متاحة ليك',
                    style: TextStyle(
                        fontSize: 13, fontWeight: FontWeight.w800)),
                const SizedBox(height: 8),
                if (state.available.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: Text('مفيش كوبونات متاحة دلوقتي')),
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
                    child: Text(state.errorMessage!,
                        style: const TextStyle(
                            fontSize: 11, color: Colors.red)),
                  ),
                if (historyEnabled && state.history.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('اتستخدمتها قبل كده',
                      style: TextStyle(
                          fontSize: 13, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 8),
                  for (final coupon in state.history)
                    _CouponCard(coupon: coupon),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}

class _CouponCard extends StatelessWidget {
  const _CouponCard({required this.coupon, this.using = false, this.onUse});

  final StoreCoupon coupon;
  final bool using;
  final VoidCallback? onUse;

  @override
  Widget build(BuildContext context) {
    final active = coupon.state == StoreCouponState.active;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(coupon.title,
                      style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: active ? null : Colors.grey)),
                  const SizedBox(height: 2),
                  Text(coupon.terms,
                      style: const TextStyle(
                          fontSize: 10, color: Colors.grey)),
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.deepPurple),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(coupon.code,
                        style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Colors.deepPurple,
                            letterSpacing: 1)),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            if (active)
              using
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : FilledButton(
                      onPressed: onUse,
                      child: const Text('استخدام',
                          style: TextStyle(fontSize: 12)),
                    )
            else
              Text(coupon.state.arabicLabel,
                  style: const TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                      fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
