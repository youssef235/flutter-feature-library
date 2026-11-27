/// Typed mount-time configuration (rule 9): `search_sort_enabled: yes`.
final class BookingSearchConfig {
  const BookingSearchConfig({this.sortEnabled = true});

  /// Whether the sort chips row shows (design b11).
  final bool sortEnabled;

  factory BookingSearchConfig.fromMap(Map<String, String> values) {
    final v = values['search_sort_enabled'];
    return BookingSearchConfig(
      sortEnabled: switch (v) {
        null || 'yes' => true,
        'no' => false,
        _ => throw ArgumentError.value(
          v,
          'search_sort_enabled',
          'Unknown search_sort_enabled value.',
        ),
      },
    );
  }
}
