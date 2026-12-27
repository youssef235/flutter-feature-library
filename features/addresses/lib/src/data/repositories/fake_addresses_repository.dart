import '../../domain/entities/address_city.dart';
import '../../domain/entities/saved_address.dart';
import '../../domain/repositories/addresses_repository.dart';

/// In-memory default: previews and tests run without a backend. Mirrors the
/// server rules: first address becomes default, deleting the default
/// promotes the newest remaining address.
final class FakeAddressesRepository implements AddressesRepository {
  final Map<String, List<SavedAddress>> _byUser = {};
  int _nextId = 1;

  List<SavedAddress> _list(String userId) =>
      _byUser.putIfAbsent(userId, () => <SavedAddress>[]);

  /// Two cities with owner-set prices, so a preview can show the picker.
  @override
  Future<List<AddressCity>> cities() async => const [
    AddressCity(id: 'cty-giza', name: 'الجيزة', price: 45),
    AddressCity(id: 'cty-cairo', name: 'القاهرة', price: 60),
  ];

  @override
  Future<List<SavedAddress>> list(String userId) async =>
      List.unmodifiable(_list(userId));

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
    final addresses = _list(userId);
    final isDefault = addresses.isEmpty || makeDefault;
    final created = SavedAddress(
      phone: phone,
      note: note,
      cityId: cityId,
      id: _nextId++,
      label: label,
      details: details,
      isDefault: isDefault,
    );
    if (isDefault) {
      for (var i = 0; i < addresses.length; i++) {
        addresses[i] = addresses[i].copyWith(isDefault: false);
      }
    }
    addresses.add(created);
    return created;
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
    final addresses = _list(userId);
    final index = addresses.indexWhere((a) => a.id == addressId);
    if (index < 0) {
      throw const AddressesException('not_found', 'هذا العنوان غير موجود');
    }
    final updated = addresses[index].copyWith(
      label: label,
      details: details,
      phone: phone,
      note: note,
    );
    addresses[index] = updated;
    return updated;
  }

  @override
  Future<void> remove(String userId, int addressId) async {
    final addresses = _list(userId);
    final index = addresses.indexWhere((a) => a.id == addressId);
    if (index < 0) {
      throw const AddressesException('not_found', 'هذا العنوان غير موجود');
    }
    final wasDefault = addresses[index].isDefault;
    addresses.removeAt(index);
    if (wasDefault && addresses.isNotEmpty) {
      addresses[addresses.length - 1] = addresses[addresses.length - 1]
          .copyWith(isDefault: true);
    }
  }

  @override
  Future<SavedAddress> setDefault(String userId, int addressId) async {
    final addresses = _list(userId);
    final index = addresses.indexWhere((a) => a.id == addressId);
    if (index < 0) {
      throw const AddressesException('not_found', 'هذا العنوان غير موجود');
    }
    for (var i = 0; i < addresses.length; i++) {
      addresses[i] = addresses[i].copyWith(isDefault: false);
    }
    addresses[index] = addresses[index].copyWith(isDefault: true);
    return addresses[index];
  }
}
