/// How a field is edited in the form.
enum AdminFieldType { text, multiline, number, toggle, icon, image, reference }

/// One editable field of a collection record. [key] is the JSON key sent
/// to and read from the backend.
final class AdminField {
  const AdminField({
    required this.key,
    required this.label,
    this.type = AdminFieldType.text,
    this.required = false,
    this.refCollection,
  });

  final String key;
  final String label;
  final AdminFieldType type;
  final bool required;

  /// For [AdminFieldType.reference]: the collection whose records are the
  /// choices; the stored value is the chosen record id.
  final String? refCollection;
}

/// A manageable list of content (e.g. store categories, menu items).
final class AdminCollection {
  const AdminCollection({
    required this.id,
    required this.label,
    required this.fields,
    this.titleKey = 'name',
    this.subtitleKey,
    this.readOnlyKeys = const {},
  });

  /// Computed server fields. They are shown nowhere in the form and never
  /// sent back on write (the backend rejects them as read-only).
  final Set<String> readOnlyKeys;

  /// The path segment under `admin/apps/{appId}/`.
  final String id;
  final String label;
  final List<AdminField> fields;

  /// The record field shown as the row title / subtitle.
  final String titleKey;
  final String? subtitleKey;
}

/// One content record. [id] is null until the backend has created it.
final class AdminRecord {
  const AdminRecord({this.id, this.values = const {}});

  final String? id;
  final Map<String, Object?> values;

  String? text(String key) {
    final v = values[key];
    return v == null ? null : '$v';
  }

  AdminRecord withValue(String key, Object? value) =>
      AdminRecord(id: id, values: {...values, key: value});
}

/// A picked image the host's picker returns for upload.
final class AdminPickedImage {
  const AdminPickedImage({required this.filename, required this.bytes});

  final String filename;
  final List<int> bytes;
}

/// Lets the host supply an image picker (file chooser) without this
/// feature depending on a platform plugin.
typedef AdminImagePicker = Future<AdminPickedImage?> Function();
