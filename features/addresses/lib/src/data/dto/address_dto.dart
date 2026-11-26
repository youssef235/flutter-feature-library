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
          isDefault: json['isDefault'] as bool? ?? false,
        ),
      );

  /// Request body for add/update: id and isDefault are server-owned.
  Map<String, dynamic> toRequestJson({bool makeDefault = false}) => {
        'label': address.label,
        'details': address.details,
        if (makeDefault) 'makeDefault': true,
      };
}
