/// Which of a customer's own fields the edit screen lets them change.
///
/// The values mirror the `editable_fields` options declared in the profile
/// manifest (`name_only`, `name_and_phone`, `full`).
enum EditableFields {
  nameOnly,
  nameAndPhone,
  full;

  static EditableFields parse(String value) => switch (value) {
    'name_only' => nameOnly,
    'name_and_phone' => nameAndPhone,
    'full' => full,
    _ => throw ArgumentError.value(
      value,
      'editable_fields',
      'Unknown editable_fields option.',
    ),
  };
}

/// Typed mount-time configuration (rule 9): the host passes it to
/// `ProfileFeature`, never edits feature code.
///
/// The manifest also declares `avatar` (enabled, disabled). The profile has no
/// picture surface yet - no field on the entity the app edits, no picker on
/// the screen - so there is nothing here for it to switch; the manifest marks
/// it as not customer-editable until that surface exists.
final class ProfileConfig {
  const ProfileConfig({this.editableFields = EditableFields.full});

  final EditableFields editableFields;

  static const ProfileConfig defaults = ProfileConfig();

  /// Parses the string map form the platform stores for the app, e.g.
  /// `{'editable_fields': 'name_and_phone'}`.
  factory ProfileConfig.fromMap(Map<String, String> values) {
    final raw = values['editable_fields'];
    return ProfileConfig(
      editableFields: raw == null
          ? EditableFields.full
          : EditableFields.parse(raw),
    );
  }
}
