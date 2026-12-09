import '../entities/address_city.dart';
import '../entities/saved_address.dart';

/// Per-user saved-address persistence. Exactly one default per user.
abstract interface class AddressesRepository {
  /// The cities this app ships to, each with the owner's delivery price.
  Future<List<AddressCity>> cities();

  /// The user's addresses, oldest first.
  Future<List<SavedAddress>> list(String userId);

  /// Adds an address; the first one becomes the default, and an explicit
  /// [makeDefault] switches the default to the new address.
  Future<SavedAddress> add(
    String userId,
    String label,
    String details, {
    String? phone,
    String? note,
    String? cityId,
    bool makeDefault = false,
  });

  /// Edits label/details; the default flag is untouched.
  Future<SavedAddress> update(
    String userId,
    int addressId,
    String label,
    String details, {
    String? phone,
    String? note,
    String? cityId,
  });

  /// Deletes; deleting the default promotes the newest remaining one.
  Future<void> remove(String userId, int addressId);

  /// Makes [addressId] the default and clears the rest.
  Future<SavedAddress> setDefault(String userId, int addressId);
}

/// Domain failure for the addresses feature; [message] is user-presentable.
final class AddressesException implements Exception {
  const AddressesException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'AddressesException($code): $message';
}
