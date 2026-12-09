import '../../domain/entities/saved_address.dart';

/// Wire DTO for the backend `AddressResponse`: camelCase keys
/// (`id`, `label`, `details`, `isDefault`).
final class AddressDto {
  const AddressDto({required this.address});

  final SavedAddress address;

  factory AddressDto.of(SavedAddress address) => AddressDto(address: address);

  factory AddressDto.fromJson(Map<String, dynamic> json) => AddressDto(
    address: SavedAddress(
      id: (json['id'] as num).toInt(),
      label: json['label'] as String,
      details: json['details'] as String,
      phone: json['phone'] as String?,
      note: json['note'] as String?,
      cityId: json['cityId'] as String?,
      cityName: json['cityName'] as String?,
      isDefault: json['isDefault'] as bool? ?? false,
    ),
  );

  /// Request body for add/update: id and isDefault are server-owned.
  Map<String, dynamic> toRequestJson({bool makeDefault = false}) => {
    'label': address.label,
    'details': address.details,
    if (address.phone != null) 'phone': address.phone,
    if (address.note != null) 'note': address.note,
    if (address.cityId != null && address.cityId!.isNotEmpty)
      'cityId': address.cityId,
    if (makeDefault) 'makeDefault': true,
  };
}
