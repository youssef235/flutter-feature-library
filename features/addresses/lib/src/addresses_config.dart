/// Typed mount-time configuration for the addresses feature (rule 9):
/// the host passes it to `AddressesFeature`, never edits feature code.
///
/// Defaults match the `configuration` block in module.yaml:
/// `max_addresses: unlimited`.
final class AddressesConfig {
  const AddressesConfig({this.maxAddresses});

  /// Cap on saved addresses per user; null means unlimited. The design
  /// (ro1) shows no cap; a template may set one.
  final int? maxAddresses;

  /// Parses the string map form the composition engine reads out of
  /// module.yaml configuration values, e.g. `{'max_addresses': '5'}`.
  factory AddressesConfig.fromMap(Map<String, String> values) {
    final cap = values['max_addresses'];
    return AddressesConfig(
      maxAddresses: switch (cap) {
        null || 'unlimited' => null,
        '5' => 5,
        '10' => 10,
        _ => throw ArgumentError.value(
          cap,
          'max_addresses',
          'Unknown max_addresses value.',
        ),
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      other is AddressesConfig && other.maxAddresses == maxAddresses;

  @override
  int get hashCode => maxAddresses.hashCode;
}
