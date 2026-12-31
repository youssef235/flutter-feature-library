/// Opening the addresses screen loads the customer's addresses.
///
/// `addresses` is in the `shared` loader group, and that group's branch in
/// `_ensureGroup` loaded nothing at all. The cubit's first state is `loading`,
/// so the screen drew a spinner that never stopped — on every build, for every
/// customer (31 Dec 2026, seen on the pharmacy preview: still turning after
/// 35 seconds).
library;

import 'package:app_core/app_core.dart';
import 'package:banna_app/main.dart';
import 'package:feature_addresses/feature_addresses.dart';
import 'package:feature_addresses/src/domain/entities/address_city.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

final class _RecordingAddresses implements AddressesRepository {
  final listed = <String>[];

  @override
  Future<List<AddressCity>> cities() async => const [];

  @override
  Future<List<SavedAddress>> list(String userId) async {
    listed.add(userId);
    return const [];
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
  }) async => throw UnimplementedError();

  @override
  Future<SavedAddress> update(
    String userId,
    int addressId,
    String label,
    String details, {
    String? phone,
    String? note,
    String? cityId,
  }) async => throw UnimplementedError();

  @override
  Future<void> remove(String userId, int addressId) async =>
      throw UnimplementedError();

  @override
  Future<SavedAddress> setDefault(String userId, int addressId) async =>
      throw UnimplementedError();
}

void main() {
  testWidgets('opening the addresses screen loads them instead of spinning', (
    tester,
  ) async {
    final eventBus = EventBus();
    final context = FeatureContext(
      eventBus: eventBus,
      storage: InMemoryKeyValueStore(),
    );
    final repo = _RecordingAddresses();
    final features = <FeatureModule>[
      AuthFeature()..init(context),
      AddressesFeature(repository: repo)..init(context),
    ];
    await tester.pumpWidget(
      BannaApp(
        eventBus: eventBus,
        features: features,
        apiClient: HttpApiClient(baseUrl: 'https://x.test'),
      ),
    );
    await tester.pumpAndSettle();

    eventBus.emit(
      const UserSignedIn(
        AuthSession(
          userId: 'owner-1',
          email: 'o@x.test',
          displayName: 'Owner',
          token: 'owner-token',
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    tester
        .state<NavigatorState>(find.byType(Navigator).first)
        .pushNamed(AddressesFeature.addressesRoute);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(
      repo.listed,
      contains('owner-1'),
      reason: 'the screen opened but nothing asked the repository for them',
    );
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });
}
