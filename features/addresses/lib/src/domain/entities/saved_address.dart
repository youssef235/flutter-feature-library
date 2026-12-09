/// A saved delivery address (design ro1: العناوين المحفوظة). Exactly one
/// address per user is the default ([isDefault]); the server enforces it.
final class SavedAddress {
  const SavedAddress({
    required this.id,
    required this.label,
    required this.details,
    this.phone,
    this.note,
    this.cityId,
    this.cityName,
    this.isDefault = false,
  });

  /// Server-assigned id; 0 before the first save in offline runs.
  final int id;

  /// "المنزل" / "الشغل" / "بيت العيلة" — freeform per the design.
  final String label;

  /// "١٢ شارع التحرير، الدور ٣، شقة ٧ — المعادي، القاهرة".
  final String details;

  /// Contact line (design s8: "موبايل: ٠١١٢٢١١٨٧٧٩"); optional.
  final String? phone;

  /// Courier note (design s8: "الاستقبال يستلم نيابة عني"); optional.
  final String? note;

  /// The delivery city the owner priced; null until the customer picks one.
  final String? cityId;
  final String? cityName;
  final bool isDefault;

  SavedAddress copyWith({
    int? id,
    String? label,
    String? details,
    String? phone,
    String? note,
    String? cityId,
    String? cityName,
    bool? isDefault,
  }) => SavedAddress(
    id: id ?? this.id,
    label: label ?? this.label,
    details: details ?? this.details,
    phone: phone ?? this.phone,
    note: note ?? this.note,
    cityId: cityId ?? this.cityId,
    cityName: cityName ?? this.cityName,
    isDefault: isDefault ?? this.isDefault,
  );

  @override
  bool operator ==(Object other) =>
      other is SavedAddress &&
      other.id == id &&
      other.label == label &&
      other.details == details &&
      other.phone == phone &&
      other.note == note &&
      other.cityId == cityId &&
      other.cityName == cityName &&
      other.isDefault == isDefault;

  @override
  int get hashCode => Object.hash(id, label, details, phone, note, cityId, cityName, isDefault);
}
