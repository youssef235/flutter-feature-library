part of 'store_coupons_cubit.dart';

enum StoreCouponsStatus { idle, loading, ready, failure }

/// State for the store coupon wallet (design so2).
final class StoreCouponsState {
  const StoreCouponsState({
    this.status = StoreCouponsStatus.idle,
    this.available = const [],
    this.history = const [],
    this.usingCode,
    this.errorMessage,
  });

  final StoreCouponsStatus status;
  final List<StoreCoupon> available;
  final List<StoreCoupon> history;

  /// The code whose استخدام tap is in flight.
  final String? usingCode;
  final String? errorMessage;

  StoreCouponsState copyWith({
    StoreCouponsStatus? status,
    List<StoreCoupon>? available,
    List<StoreCoupon>? history,
    String? Function()? usingCode,
    String? Function()? errorMessage,
  }) =>
      StoreCouponsState(
        status: status ?? this.status,
        available: available ?? this.available,
        history: history ?? this.history,
        usingCode: usingCode != null ? usingCode() : this.usingCode,
        errorMessage:
            errorMessage != null ? errorMessage() : this.errorMessage,
      );
}
