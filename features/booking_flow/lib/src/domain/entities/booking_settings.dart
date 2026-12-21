import 'package:flutter/foundation.dart' show debugPrint;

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

  /// What the app falls back to when the server did not price a deposit.
  static const BookingSettings noDeposit = BookingSettings(
    depositEnabled: false,
  );

  factory BookingSettings.fromJson(Map<String, dynamic>? json) {
    if (json == null) return noDeposit;
    final pct = json['depositPercent'];
    if (pct is! num) {
      // The server did not price a deposit. A percentage the app makes up is a
      // number the owner never set, so the only honest choice is «ادفع في
      // المكان» alone.
      debugPrint(
        '[booking] the server sent no settings.depositPercent; '
        'the deposit option is hidden rather than guessed',
      );
      return noDeposit;
    }
    return BookingSettings(
      depositEnabled: (json['depositEnabled'] as bool?) ?? true,
      depositPercent: pct.round().clamp(0, 100),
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
