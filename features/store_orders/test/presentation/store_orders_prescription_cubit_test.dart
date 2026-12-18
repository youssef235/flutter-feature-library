import 'package:app_core/app_core.dart';
import 'package:feature_store_orders/feature_store_orders.dart';
import 'package:flutter_test/flutter_test.dart';

/// A picker that answers with one photo, or with nothing when the customer
/// backs out.
final class _Picker implements PrescriptionPicker {
  _Picker({this.photo});

  final PickedPhoto? photo;
  int calls = 0;

  @override
  Future<PickedPhoto?> pick() async {
    calls++;
    return photo;
  }
}

void main() {
  late EventBus eventBus;
  final photo = PickedPhoto(
    bytes: const [0xFF, 0xD8, 0xFF, 0xE0, 0, 16, 0xFF, 0xD9],
    contentType: 'image/jpeg',
  );

  setUp(() => eventBus = EventBus());
  tearDown(() => eventBus.dispose());

  test('a picked photo lands on the order and the screen sees it', () async {
    final repo = FakeStoreOrdersRepository();
    final picker = _Picker(photo: photo);
    final cubit = StoreOrdersCubit(
      repository: repo,
      eventBus: eventBus,
      prescriptionPicker: picker,
    );
    await cubit.openTracking('u1', 'SO-2841');
    expect(cubit.state.detail?.hasPrescription, isFalse);

    await cubit.uploadPrescription();

    expect(picker.calls, 1);
    expect(cubit.state.prescriptionStatus, StoreOrdersStatus.ready);
    expect(cubit.state.detail?.hasPrescription, isTrue);
    expect(repo.hasPrescription('SO-2841'), isTrue);
  });

  test('backing out of the picker changes nothing', () async {
    final cubit = StoreOrdersCubit(
      repository: FakeStoreOrdersRepository(),
      eventBus: eventBus,
      prescriptionPicker: _Picker(),
    );
    await cubit.openTracking('u1', 'SO-2841');

    await cubit.uploadPrescription();

    expect(cubit.state.prescriptionStatus, StoreOrdersStatus.idle);
    expect(cubit.state.detail?.hasPrescription, isFalse);
  });

  test('with no picker mounted the upload is not offered', () async {
    final cubit = StoreOrdersCubit(
      repository: FakeStoreOrdersRepository(),
      eventBus: eventBus,
    );
    expect(cubit.canUploadPrescription, isFalse);
  });

  test('a refused upload keeps the order and says why', () async {
    final cubit = StoreOrdersCubit(
      repository: _RefusingOrders(),
      eventBus: eventBus,
      prescriptionPicker: _Picker(photo: photo),
    );
    await cubit.openTracking('u1', 'SO-2841');

    await cubit.uploadPrescription();

    expect(cubit.state.prescriptionStatus, StoreOrdersStatus.failure);
    expect(cubit.state.prescriptionError, contains('image'));
    expect(cubit.state.detailStatus, StoreOrdersStatus.ready);
  });
}

/// A repository whose upload is refused the way the server refuses a page
/// renamed to .jpg.
final class _RefusingOrders implements StoreOrdersRepository {
  final FakeStoreOrdersRepository _fake = FakeStoreOrdersRepository();

  @override
  Future<List<StoreOrder>> orders(String userId, String tab) =>
      _fake.orders(userId, tab);

  @override
  Future<StoreOrderDetail> order(String userId, String number) =>
      _fake.order(userId, number);

  @override
  Future<void> attachPrescription(
    String userId,
    String number, {
    required List<int> bytes,
    required String contentType,
  }) async => throw const StoreOrdersException(
    'invalid',
    'The prescription must be an image.',
  );
}
