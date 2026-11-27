/// Typed mount-time configuration for the coupons feature (rule 9):
/// the host passes it to `CouponsFeature`, never edits feature code.
///
/// Defaults match the `configuration` block in module.yaml:
/// `progress_visible: yes`.
final class CouponsConfig {
  const CouponsConfig({this.progressVisible = true});

  /// Whether the "قريب من كوبون جديد!" progress card renders. The design
  /// (ro2) shows it; a template may hide it.
  final bool progressVisible;

  /// Parses the string map form the composition engine reads out of
  /// module.yaml configuration values, e.g. `{'progress_visible': 'no'}`.
  factory CouponsConfig.fromMap(Map<String, String> values) {
    final visible = values['progress_visible'];
    return CouponsConfig(
      progressVisible: switch (visible) {
        null || 'yes' => true,
        'no' => false,
        _ => throw ArgumentError.value(
          visible,
          'progress_visible',
          'Unknown progress_visible value.',
        ),
      },
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CouponsConfig && other.progressVisible == progressVisible;

  @override
  int get hashCode => progressVisible.hashCode;
}
