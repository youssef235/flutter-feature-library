import '../entities/saved_address.dart';

/// Per-user saved-address persistence. Exactly one default per user.
abstract interface class AddressesRepository {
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
