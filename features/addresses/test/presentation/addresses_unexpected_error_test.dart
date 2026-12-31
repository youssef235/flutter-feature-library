/// A load that fails for a reason nobody listed still ends.
///
/// The screen draws a spinner for `loading` and nothing else. The cubit caught
/// only `AddressesException`, so a reply it could not read (a shape change, a
/// cast) left the status at `loading` for good: the customer saw a spinner
/// with no message and no way out (31 Dec 2026, seen on the pharmacy preview).
library;

import 'package:app_core/app_core.dart';
import 'package:feature_addresses/feature_addresses.dart';
// The city entity is not part of the feature's public surface; this test only
// needs it to satisfy the repository interface.
import 'package:feature_addresses/src/domain/entities/address_city.dart';
import 'package:flutter_test/flutter_test.dart';

/// A repository whose every call fails the way a real one can: not with the
/// domain's own exception, but with whatever the parser threw.
final class _BrokenAddresses implements AddressesRepository {
  @override
  Future<List<AddressCity>> cities() async => const [];

  @override
  Future<List<SavedAddress>> list(String userId) async =>
      throw StateError('the reply was not the shape the parser expected');

  @override
  Future<SavedAddress> add(
    String userId,
    String label,
    String details, {
    String? phone,
    String? note,
    String? cityId,
    bool makeDefault = false,
  }) async => throw StateError('add failed unexpectedly');

  @override
  Future<SavedAddress> update(
    String userId,
    int addressId,
    String label,
    String details, {
    String? phone,
    String? note,
    String? cityId,
  }) async => throw StateError('update failed unexpectedly');

  @override
  Future<void> remove(String userId, int addressId) async =>
      throw StateError('remove failed unexpectedly');

  @override
  Future<SavedAddress> setDefault(String userId, int addressId) async =>
      throw StateError('setDefault failed unexpectedly');
}

void main() {
  tearDown(AppMoney.reset);

  test('a load that throws something unexpected stops the spinner', () async {
    AppMoney.apply(languageCode: 'en');
    final cubit = AddressesCubit(
      repository: _BrokenAddresses(),
      eventBus: EventBus(),
    );
    addTearDown(cubit.close);

    await cubit.loadFor('u-1');

    expect(cubit.state.status, AddressesStatus.failure);
    expect(cubit.state.errorMessage, AddressesStrings.en.loadFailed);
  });

  test('an add that throws something unexpected stops the busy state', () async {
    AppMoney.apply(languageCode: 'en');
    final cubit = AddressesCubit(
      repository: _BrokenAddresses(),
      eventBus: EventBus(),
    );
    addTearDown(cubit.close);
    // The load fails too, which is the point: the user is on the screen with a
    // name set and a save that also fails.
    await cubit.loadFor('u-1');

    final ok = await cubit.add('Home', '12 Test street');

    expect(ok, isFalse);
    expect(cubit.state.status, AddressesStatus.failure);
    expect(cubit.state.errorMessage, AddressesStrings.en.saveFailed);
  });
}
