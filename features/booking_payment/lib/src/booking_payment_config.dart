/// Mounted configuration for [BookingPaymentFeature].
final class BookingPaymentConfig {
  const BookingPaymentConfig({this.onlineEnabled = true});

  /// Whether the deposit can be paid online. The owner's Paymob setup is the
  /// real gate and is read from the server; this is the mount switch.
  final bool onlineEnabled;

  static BookingPaymentConfig fromMap(Map<String, Object?>? map) {
    if (map == null) return const BookingPaymentConfig();
    return BookingPaymentConfig(onlineEnabled: map['online_enabled'] != 'no');
  }
}
