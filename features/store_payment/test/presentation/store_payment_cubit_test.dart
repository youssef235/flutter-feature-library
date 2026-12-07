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
    await cubit.loadFor('u1', total: 4292, orderNumber: 'SO-1');
    expect(cubit.state.methods, hasLength(2));
    expect(cubit.state.methods.first.last4, '4210');
    expect(cubit.state.total, 4292);
    expect(cubit.state.choice, StorePaymentChoice.savedCard);
  });

  test('selecting installments prices the 3 plans', () async {
    await cubit.loadFor('u1', total: 4292, orderNumber: 'SO-1');
    await cubit.select(StorePaymentChoice.installments);
    expect(cubit.state.plans, hasLength(3));
    // Design s9: ٣ شهور ١٬٤٦٣ / ٦ شهور ٧٥٣ / ١٢ شهر ٣٩٥.
    expect(cubit.state.plans[0].monthlyAmount, 1463);
    expect(cubit.state.plans[1].monthlyAmount, 753);
    expect(cubit.state.plans[2].monthlyAmount, 395);
    expect(cubit.state.selectedMonths, 3);
  });

  test('an online payment completes only after the gateway says PAID',
      () async {
    final online = StorePaymentCubit(
      repository: repository,
      eventBus: bus,
      pollInterval: const Duration(milliseconds: 10),
      pollTimeout: const Duration(seconds: 2),
    );
    addTearDown(online.close);
    await online.loadFor('u1', total: 4292, orderNumber: 'SO-1');
    final completed = bus.on<StorePaymentCompleted>().first;
    await online.select(StorePaymentChoice.savedCard);

    await online.pay();
    expect(online.state.completed, isFalse, reason: 'nothing paid yet');
    expect(online.state.phase, PaymentIntentPhase.waiting);

    final intentId = online.state.intent!.id;
    repository.settle(intentId, PaymentIntentStatus.paid);
    final event = await completed;

    expect(event.installmentMonths, isNull);
    expect(event.methodLabel, 'البطاقة');
    expect(event.total, 4292);
    expect(online.state.completed, isTrue);
  });

  test('pay on cash on delivery carries no plan', () async {
    await cubit.loadFor('u1', total: 4292, orderNumber: 'SO-1');
    StorePaymentCompleted? event;
    final sub = bus.on<StorePaymentCompleted>().listen((e) => event = e);
    addTearDown(sub.cancel);
    await cubit.select(StorePaymentChoice.cashOnDelivery);
    await cubit.pay();
    await Future<void>.delayed(Duration.zero);
    expect(event!.methodLabel, 'الدفع عند الاستلام');
    expect(event!.installmentMonths, isNull);
  });

  test('an option that is not built yet pays nothing', () async {
    await cubit.loadFor('u1', total: 4292, orderNumber: 'SO-1');
    var completed = 0;
    final sub = bus.on<StorePaymentCompleted>().listen((_) => completed++);
    addTearDown(sub.cancel);
    await cubit.select(StorePaymentChoice.installments);
    await cubit.pay();
    await Future<void>.delayed(Duration.zero);
    expect(completed, 0);
    expect(cubit.state.completed, isFalse);
    expect(cubit.state.intent, isNull);
  });

  test('a bad card is rejected with a friendly error', () async {
    expect(
      () =>
          repository.addCard('u1', brand: 'فيزا', last4: '42', expiry: '09/28'),
      throwsA(isA<StorePaymentException>()),
    );
  });
}
