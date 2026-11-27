import 'package:app_core/app_core.dart';
import 'package:feature_store_payment/feature_store_payment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeStorePaymentRepository repository;
  late EventBus bus;
  late StorePaymentCubit cubit;

  setUp(() {
    repository = FakeStorePaymentRepository();
    bus = EventBus();
    cubit = StorePaymentCubit(repository: repository, eventBus: bus);
  });

  tearDown(() => cubit.close());

  test('loads the design methods and the order total', () async {
    await cubit.loadFor('u1', total: 4292);
    expect(cubit.state.methods, hasLength(2));
    expect(cubit.state.methods.first.last4, '4210');
    expect(cubit.state.total, 4292);
    expect(cubit.state.choice, StorePaymentChoice.savedCard);
  });

  test('selecting installments prices the 3 plans', () async {
    await cubit.loadFor('u1', total: 4292);
    await cubit.select(StorePaymentChoice.installments);
    expect(cubit.state.plans, hasLength(3));
    // Design s9: ٣ شهور ١٬٤٦٣ / ٦ شهور ٧٥٣ / ١٢ شهر ٣٩٥.
    expect(cubit.state.plans[0].monthlyAmount, 1463);
    expect(cubit.state.plans[1].monthlyAmount, 753);
    expect(cubit.state.plans[2].monthlyAmount, 395);
    expect(cubit.state.selectedMonths, 3);
  });

  test('pay emits the completed event with the chosen plan', () async {
    await cubit.loadFor('u1', total: 4292);
    final completed = expectLater(
      bus.on<StorePaymentCompleted>(),
      emits(isA<StorePaymentCompleted>()),
    );
    await cubit.select(StorePaymentChoice.installments);
    cubit.selectInstallment(6);
    await cubit.pay();
    await completed;
    expect(cubit.state.completed, isTrue);
  });

  test('pay on cash on delivery carries no plan', () async {
    await cubit.loadFor('u1', total: 4292);
    StorePaymentCompleted? event;
    final sub = bus.on<StorePaymentCompleted>().listen((e) => event = e);
    addTearDown(sub.cancel);
    await cubit.select(StorePaymentChoice.cashOnDelivery);
    await cubit.pay();
    await Future<void>.delayed(Duration.zero);
    expect(event!.methodLabel, 'الدفع عند الاستلام');
    expect(event!.installmentMonths, isNull);
  });

  test('a bad card is rejected with a friendly error', () async {
    expect(
      () =>
          repository.addCard('u1', brand: 'فيزا', last4: '42', expiry: '09/28'),
      throwsA(isA<StorePaymentException>()),
    );
  });
}
