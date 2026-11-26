part of 'coupons_cubit.dart';

enum CouponsStatus { loading, ready, submitting, failure }

/// Immutable view model for the coupons screen.
final class CouponsState {
  const CouponsState({
    this.status = CouponsStatus.loading,
    this.active = const [],
    this.expired = const [],
    this.progress,
    this.errorMessage,
  });

  final CouponsStatus status;
  final List<Coupon> active;
  final List<Coupon> expired;
  final CouponProgress? progress;
  final String? errorMessage;

  CouponsState copyWith({
    CouponsStatus? status,
    List<Coupon>? active,
    List<Coupon>? expired,
    CouponProgress? progress,
    String? Function()? errorMessage,
  }) =>
      CouponsState(
        status: status ?? this.status,
        active: active ?? this.active,
        expired: expired ?? this.expired,
        progress: progress ?? this.progress,
        errorMessage:
            errorMessage != null ? errorMessage() : this.errorMessage,
      );
}
