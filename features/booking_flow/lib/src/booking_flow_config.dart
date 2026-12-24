/// Typed mount-time configuration for the booking flow feature
/// (rule 9): the host passes it to `BookingFlowFeature`, never edits
/// feature code.
///
/// Defaults match the `configuration` block in module.yaml:
/// `deposit_option_enabled: yes`.
final class BookingFlowConfig {
  const BookingFlowConfig({
    this.depositOptionEnabled = true,
    this.payOnlineEnabled = false,
  });

  /// Whether the ادفع عربون (٢٥٪) choice shows on the confirmation
  /// (design b6); when off, only ادفع كامل remains.
  final bool depositOptionEnabled;

  /// Whether this app can take money online (it has the payment feature).
  /// A deposit is still asked for either way; without this, the screens say
  /// the deposit is paid at the venue on arrival instead of leaving the
  /// customer to wonder how they are supposed to pay it.
  final bool payOnlineEnabled;

  static const BookingFlowConfig defaults = BookingFlowConfig();

  /// Parses the string map form the composition engine reads out of
  /// module.yaml configuration values, e.g.
  /// `{'deposit_option_enabled': 'no'}`.
  factory BookingFlowConfig.fromMap(
    Map<String, String> values, {
    bool payOnlineEnabled = false,
  }) {
    final enabled = values['deposit_option_enabled'];
    return BookingFlowConfig(
      payOnlineEnabled: payOnlineEnabled,
      depositOptionEnabled: switch (enabled) {
        null || 'yes' => true,
        'no' => false,
        _ => throw ArgumentError.value(
          enabled,
          'deposit_option_enabled',
          'Unknown deposit_option_enabled value.',
        ),
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      other is BookingFlowConfig &&
      other.depositOptionEnabled == depositOptionEnabled &&
      other.payOnlineEnabled == payOnlineEnabled;

  @override
  int get hashCode => Object.hash(depositOptionEnabled, payOnlineEnabled);
}
