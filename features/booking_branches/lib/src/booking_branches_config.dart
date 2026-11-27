/// Typed mount-time configuration (rule 9): `directions_enabled: yes`.
final class BookingBranchesConfig {
  const BookingBranchesConfig({this.directionsEnabled = true});

  /// Whether the الاتجاهات button shows (design bo1).
  final bool directionsEnabled;

  factory BookingBranchesConfig.fromMap(Map<String, String> values) {
    final v = values['directions_enabled'];
    return BookingBranchesConfig(
      directionsEnabled: switch (v) {
        null || 'yes' => true,
        'no' => false,
        _ => throw ArgumentError.value(
          v,
          'directions_enabled',
          'Unknown directions_enabled value.',
        ),
      },
    );
  }
}
