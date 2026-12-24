import 'package:app_core/app_core.dart';

import '../../domain/entities/address_city.dart';
import '../../domain/entities/saved_address.dart';
import '../../addresses_strings.dart';
import '../../domain/repositories/addresses_repository.dart';
import '../dto/address_dto.dart';

/// Addresses repository against the platform backend
/// (`/api/v1/addresses/{userId}`).
final class SpringBootAddressesRepository implements AddressesRepository {
  const SpringBootAddressesRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  AddressesException _failure(ApiException e) => e.statusCode == 404
      ? AddressesException(
          'not_found',
          AddressesStrings.forAppLanguage.notFound,
        )
      : AddressesException('server', e.message);

  @override
  Future<List<SavedAddress>> list(String userId) async {
    try {
      final json = await _apiClient.getJson('addresses/$userId');
      final items = json['addresses'] as List<dynamic>? ?? const [];
      return items
          .map((e) => AddressDto.fromJson(e as Map<String, dynamic>).address)
          .toList(growable: false);
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<List<AddressCity>> cities() async {
    try {
      final json = await _apiClient.getJson('store-shipping/cities');
      final raw = json['cities'] as List<dynamic>? ?? const [];
      return [
        for (final e in raw)
          if (e is Map<String, dynamic>)
            AddressCity(
              id: '${e['id']}',
              name: '${e['name']}',
              price: (e['price'] as num?)?.toDouble() ?? 0,
            ),
      ];
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<SavedAddress> add(
    String userId,
    String label,
    String details, {
    String? phone,
    String? note,
    String? cityId,
    bool makeDefault = false,
  }) async {
    try {
      final body = AddressDto.of(
        SavedAddress(
          id: 0,
          label: label,
          details: details,
          phone: phone,
          note: note,
          cityId: cityId,
        ),
      ).toRequestJson(makeDefault: makeDefault);
      final json = await _apiClient.postJson('addresses/$userId', body: body);
      return AddressDto.fromJson(json).address;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<SavedAddress> update(
    String userId,
    int addressId,
    String label,
    String details, {
    String? phone,
    String? note,
    String? cityId,
  }) async {
    try {
      final body = AddressDto.of(
        SavedAddress(
          id: addressId,
          label: label,
          details: details,
          phone: phone,
          note: note,
          cityId: cityId,
        ),
      ).toRequestJson();
      final json = await _apiClient.putJson(
        'addresses/$userId/$addressId',
        body: body,
      );
      return AddressDto.fromJson(json).address;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<void> remove(String userId, int addressId) async {
    try {
      await _apiClient.deleteJson('addresses/$userId/$addressId');
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<SavedAddress> setDefault(String userId, int addressId) async {
    try {
      final json = await _apiClient.postJson(
        'addresses/$userId/$addressId/default',
      );
      return AddressDto.fromJson(json).address;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }
}
