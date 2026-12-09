/// What the business owner allows at the payment step. The server sends it
/// inside `booking-catalog/home` as `settings:{depositEnabled,depositPercent}`.
final class BookingSettings {
  const BookingSettings({
    this.depositEnabled = true,
    this.depositPercent = 25,
  });

  /// When off, the only choice is «ادفع في المكان» and the booking confirms
  /// without any payment.
  final bool depositEnabled;

  /// The deposit as a percentage of the price, 0..100.
  final int depositPercent;

  static const BookingSettings defaults = BookingSettings();

  factory BookingSettings.fromJson(Map<String, dynamic>? json) {
    if (json == null) return defaults;
    final pct = json['depositPercent'];
    return BookingSettings(
      depositEnabled: (json['depositEnabled'] as bool?) ?? true,
      depositPercent: pct is num ? pct.round().clamp(0, 100) : 25,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BookingSettings &&
      other.depositEnabled == depositEnabled &&
      other.depositPercent == depositPercent;

  @override
  int get hashCode => Object.hash(depositEnabled, depositPercent);
}
