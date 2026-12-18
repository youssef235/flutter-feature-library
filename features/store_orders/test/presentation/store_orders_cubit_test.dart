import 'package:app_core/app_core.dart';
import 'package:feature_store_orders/feature_store_orders.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late EventBus eventBus;
  late StoreOrdersCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = StoreOrdersCubit(
      repository: FakeStoreOrdersRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  test('the list loads the four design orders', () async {
    await cubit.loadFor('u1');
    expect(cubit.state.status, StoreOrdersStatus.ready);
    expect(cubit.state.orders, hasLength(4));
    expect(cubit.state.orders.first.number, 'SO-2841');
  });

  test('the tabs filter the list', () async {
    await cubit.loadFor('u1');
    await cubit.selectTab('u1', StoreOrdersTab.preparing);
    expect(cubit.state.orders, hasLength(1));
    await cubit.selectTab('u1', StoreOrdersTab.onTheWay);
    expect(cubit.state.orders, hasLength(1));
    await cubit.selectTab('u1', StoreOrdersTab.delivered);
    expect(cubit.state.orders, hasLength(2));
    await cubit.selectTab('u1', StoreOrdersTab.canceled);
    expect(cubit.state.orders, isEmpty);
  });

  test('opening tracking emits the event and loads the timeline', () async {
    final viewed = expectLater(
      eventBus.on<StoreOrderTrackingViewed>(),
      emits(isA<StoreOrderTrackingViewed>()),
    );
    await cubit.openTracking('u1', 'SO-2841');
    await viewed;
    expect(cubit.state.detailStatus, StoreOrdersStatus.ready);
    final detail = cubit.state.detail!;
    expect(detail.steps, hasLength(5));
    expect(detail.steps[2].state, StoreOrderStepState.current);
    expect(detail.total, 4292);
  });

  test('an unknown order surfaces a failure, never a silent state', () async {
    await cubit.openTracking('u1', 'SO-0000');
    expect(cubit.state.detailStatus, StoreOrdersStatus.failure);
    expect(cubit.state.errorMessage, isNotEmpty);
  });

  test('an unexpected repository error ends on the failure state', () async {
    final broken = StoreOrdersCubit(
      repository: _BrokenOrders(),
      eventBus: eventBus,
    );
    await broken.loadFor('u1');
    expect(broken.state.status, StoreOrdersStatus.failure);
    expect(broken.state.errorMessage, isNotNull);
  });
}

/// A repository that throws something the cubit does not know about: the
/// state still has to end on failure, never on a spinner.
final class _BrokenOrders implements StoreOrdersRepository {
  @override
  Future<List<StoreOrder>> orders(String userId, String tab) async =>
      throw StateError('boom');

  @override
  Future<StoreOrderDetail> order(String userId, String number) async =>
      throw StateError('boom');

  @override
  Future<void> attachPrescription(
    String userId,
    String number, {
    required List<int> bytes,
    required String contentType,
  }) async => throw StateError('boom');
}
