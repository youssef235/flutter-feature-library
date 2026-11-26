part of 'addresses_cubit.dart';

enum AddressesStatus { loading, ready, submitting, failure }

/// Immutable view model for the addresses screen.
final class AddressesState {
  const AddressesState({
    this.status = AddressesStatus.loading,
    this.addresses = const [],
    this.errorMessage,
  });

  final AddressesStatus status;
  final List<SavedAddress> addresses;
  final String? errorMessage;

  SavedAddress? get defaultAddress {
    for (final address in addresses) {
      if (address.isDefault) return address;
    }
    return null;
  }

  bool get isEmpty => addresses.isEmpty;

  AddressesState copyWith({
    AddressesStatus? status,
    List<SavedAddress>? addresses,
    String? Function()? errorMessage,
  }) =>
      AddressesState(
        status: status ?? this.status,
        addresses: addresses ?? this.addresses,
        errorMessage:
            errorMessage != null ? errorMessage() : this.errorMessage,
      );
}
