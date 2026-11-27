import '../../domain/entities/store_coupon.dart';

/// DTO for `/api/v1/store-coupons/...` payloads (camelCase on the wire).
final class StoreCouponDto {
  const StoreCouponDto(this.coupon);

  final StoreCoupon coupon;

  factory StoreCouponDto.fromJson(Map<String, dynamic> json) => StoreCouponDto(
    StoreCoupon(
      code: json['code'] as String? ?? '',
      title: json['title'] as String? ?? '',
      terms: json['terms'] as String? ?? '',
      validityLabel: json['validityLabel'] as String? ?? '',
      headline: json['headline'] as String? ?? '',
      state: StoreCouponState.parse(json['state'] as String?),
    ),
  );
}

final class StoreCouponWalletDto {
  const StoreCouponWalletDto({required this.available, required this.history});

  final List<StoreCoupon> available;
  final List<StoreCoupon> history;

  factory StoreCouponWalletDto.fromJson(Map<String, dynamic> json) {
    List<StoreCoupon> parse(String key) =>
        (json[key] as List<dynamic>? ?? const [])
            .map(
              (e) => StoreCouponDto.fromJson(e as Map<String, dynamic>).coupon,
            )
            .toList(growable: false);
    return StoreCouponWalletDto(
      available: parse('available'),
      history: parse('history'),
    );
  }
}
