/// Typed mount-time configuration (rule 9): `tips_enabled: yes`.
final class BookingRatingConfig {
  const BookingRatingConfig({this.tipsEnabled = true});

  /// Whether the بقشيش choices show (design b10).
  final bool tipsEnabled;

  factory BookingRatingConfig.fromMap(Map<String, String> values) {
    final v = values['tips_enabled'];
    return BookingRatingConfig(
      tipsEnabled: switch (v) {
        null || 'yes' => true,
        'no' => false,
        _ => throw ArgumentError.value(
          v,
          'tips_enabled',
          'Unknown tips_enabled value.',
        ),
      },
    );
  }
}
