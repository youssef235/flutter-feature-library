import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../addresses_config.dart';
import '../../addresses_strings.dart';
import '../../addresses_events.dart';
import '../../domain/entities/address_city.dart';
import '../../domain/entities/saved_address.dart';
import '../../domain/repositories/addresses_repository.dart';

part 'addresses_state.dart';

/// Coordinates the saved-addresses flow (design ro1): load the user's
/// addresses, add/edit/delete, and manage the default. Pure UI + events
/// (rule 12): the cubit never knows about checkout or orders.
final class AddressesCubit extends Cubit<AddressesState> {
  AddressesCubit({
    required AddressesRepository repository,
    required EventBus eventBus,
    AddressesConfig config = const AddressesConfig(),
  }) : _repository = repository,
       _eventBus = eventBus,
       _config = config,
       super(const AddressesState());

  /// The customer's words for a failure. Arabic keeps the repository's own
  /// sentence, letter for letter; an English app reads the one the code names.
  String _failure(AddressesException e) {
    if (AppMoney.language.isArabic) return e.message;
    final s = AddressesStrings.forAppLanguage;
    return switch (e.code) {
      final code when code.endsWith('not_found') => s.notFound,
      _ => e.message,
    };
  }


  final AddressesRepository _repository;
  final EventBus _eventBus;
  final AddressesConfig _config;
  String? _userId;

  String? get userId => _userId;

  Future<void> loadFor(String userId) async {
    _userId = userId;
    emit(state.copyWith(status: AddressesStatus.loading));
    await _reload();
  }

  Future<void> _reload() async {
    try {
      final addresses = await _repository.list(_requireUser());
      emit(
        state.copyWith(
          status: AddressesStatus.ready,
          addresses: addresses,
          errorMessage: () => null,
        ),
      );
    } on AddressesException catch (e) {
      _fail(_failure(e));
    } on Object catch (_) {
      // A reply the repository could not read is still an answer: the screen
      // has to stop spinning and say so. Before this it stayed on the spinner
      // for good, with no message and no way out (31 Dec 2026).
      _fail(AddressesStrings.forAppLanguage.loadFailed);
    }
  }

  /// One place that ends a request in a failure the screen can show.
  void _fail(String message) => emit(
    state.copyWith(
      status: AddressesStatus.failure,
      errorMessage: () => message,
    ),
  );

  /// The cities the app ships to, with the owner's price for each.
  Future<List<AddressCity>> loadCities() => _repository.cities();

  /// Adds a new address. Returns false when the configured cap is hit.
  Future<bool> add(
    String label,
    String details, {
    String? phone,
    String? note,
    String? cityId,
    bool makeDefault = false,
  }) async {
    final cap = _config.maxAddresses;
    if (cap != null && state.addresses.length >= cap) {
      emit(
        state.copyWith(
          status: AddressesStatus.failure,
          errorMessage: () => AddressesStrings.forAppLanguage.limitReached,
        ),
      );
      return false;
    }
    emit(state.copyWith(status: AddressesStatus.submitting));
    try {
      final created = await _repository.add(
        _requireUser(),
        label,
        details,
        phone: phone,
        note: note,
        cityId: cityId,
        makeDefault: makeDefault,
      );
      await _reload();
      if (created.isDefault) {
        _eventBus.emit(
          DefaultAddressChanged(
            addressId: created.id,
            label: created.label,
            details: created.details,
          ),
        );
      }
      return true;
    } on AddressesException catch (e) {
      _fail(_failure(e));
      return false;
    } on Object catch (_) {
      _fail(AddressesStrings.forAppLanguage.saveFailed);
      return false;
    }
  }

  Future<bool> edit(
    int addressId,
    String label,
    String details, {
    String? phone,
    String? note,
    String? cityId,
  }) async {
    emit(state.copyWith(status: AddressesStatus.submitting));
    try {
      await _repository.update(
        _requireUser(),
        addressId,
        label,
        details,
        phone: phone,
        note: note,
        cityId: cityId,
      );
      await _reload();
      return true;
    } on AddressesException catch (e) {
      _fail(_failure(e));
      return false;
    } on Object catch (_) {
      _fail(AddressesStrings.forAppLanguage.saveFailed);
      return false;
    }
  }

  Future<void> remove(int addressId) async {
    var wasDefault = false;
    for (final address in state.addresses) {
      if (address.id == addressId) {
        wasDefault = address.isDefault;
        break;
      }
    }
    emit(state.copyWith(status: AddressesStatus.submitting));
    try {
      await _repository.remove(_requireUser(), addressId);
      await _reload();
      final promoted = state.defaultAddress;
      if (wasDefault && promoted != null) {
        _eventBus.emit(
          DefaultAddressChanged(
            addressId: promoted.id,
            label: promoted.label,
            details: promoted.details,
          ),
        );
      }
    } on AddressesException catch (e) {
      _fail(_failure(e));
    } on Object catch (_) {
      _fail(AddressesStrings.forAppLanguage.saveFailed);
    }
  }

  Future<void> makeDefault(int addressId) async {
    emit(state.copyWith(status: AddressesStatus.submitting));
    try {
      final updated = await _repository.setDefault(_requireUser(), addressId);
      await _reload();
      _eventBus.emit(
        DefaultAddressChanged(
          addressId: updated.id,
          label: updated.label,
          details: updated.details,
        ),
      );
    } on AddressesException catch (e) {
      _fail(_failure(e));
    } on Object catch (_) {
      _fail(AddressesStrings.forAppLanguage.saveFailed);
    }
  }

  String _requireUser() {
    final userId = _userId;
    if (userId == null) {
      throw const AddressesException(
        'not_loaded',
        'loadFor(userId) must run first',
      );
    }
    return userId;
  }
}
