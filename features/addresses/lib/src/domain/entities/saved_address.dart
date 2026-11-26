/// A saved delivery address (design ro1: العناوين المحفوظة). Exactly one
/// address per user is the default ([isDefault]); the server enforces it.
final class SavedAddress {
  const SavedAddress({
    required this.id,
    required this.label,
    required this.details,
    this.isDefault = false,
  });

  /// Server-assigned id; 0 before the first save in offline runs.
  final int id;

  /// "المنزل" / "الشغل" / "بيت العيلة" — freeform per the design.
  final String label;

  /// "١٢ شارع التحرير، الدور ٣، شقة ٧ — الدقي، الجيزة".
  final String details;
  final bool isDefault;

  SavedAddress copyWith({
    int? id,
    String? label,
    String? details,
    bool? isDefault,
  }) =>
      SavedAddress(
        id: id ?? this.id,
        label: label ?? this.label,
        details: details ?? this.details,
        isDefault: isDefault ?? this.isDefault,
      );

  @override
  bool operator ==(Object other) =>
      other is SavedAddress &&
      other.id == id &&
      other.label == label &&
      other.details == details &&
      other.isDefault == isDefault;

  @override
  int get hashCode => Object.hash(id, label, details, isDefault);
}
