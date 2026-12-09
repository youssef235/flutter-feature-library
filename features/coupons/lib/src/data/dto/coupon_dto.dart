import '../../domain/entities/coupon.dart';
import '../../domain/repositories/coupons_repository.dart';

/// Wire DTO for the backend `CouponDto`: camelCase keys
/// (`code`, `title`, `terms`, `validityLabel`, `state`).
final class CouponDto {
  const CouponDto({required this.coupon});

  final Coupon coupon;

  factory CouponDto.fromJson(Map<String, dynamic> json) => CouponDto(
    coupon: Coupon(
      code: json['code'] as String,
      title: json['title'] as String,
      terms: json['terms'] as String? ?? '',
      validityLabel: json['validityLabel'] as String? ?? '',
      state: switch (json['state'] as String? ?? 'active') {
        'used' => CouponState.used,
        'expired' => CouponState.expired,
        _ => CouponState.active,
      },
    ),
  );
}

/// Wire DTO for `CouponWalletResponse`.
final class CouponWalletDto {
  const CouponWalletDto({required this.wallet});

  final CouponWallet wallet;

  factory CouponWalletDto.fromJson(Map<String, dynamic> json) {
    List<Coupon> parseList(String key) =>
        (json[key] as List<dynamic>? ?? const [])
            .map((e) => CouponDto.fromJson(e as Map<String, dynamic>).coupon)
            .toList(growable: false);
    // The restaurant wallet speaks available / history; an older payload
    // says active / expired. Both land in the same wallet.
    final progress = json['progress'] as Map<String, dynamic>?;
    return CouponWalletDto(
      wallet: CouponWallet(
        active: parseList(
          json.containsKey('available') ? 'available' : 'active',
        ),
        expired: parseList(json.containsKey('history') ? 'history' : 'expired'),
        progress: progress == null
            ? null
            : CouponProgress(
                ordersRemaining: (progress['ordersRemaining'] as num? ?? 0)
                    .toInt(),
                ordersRequired: (progress['ordersRequired'] as num? ?? 0)
                    .toInt(),
                rewardTitle: progress['rewardTitle'] as String? ?? '',
              ),
      ),
    );
  }
}
