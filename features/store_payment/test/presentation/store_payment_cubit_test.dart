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

  test('a first read that times out is retried before the customer sees it',
      () async {
    // The live pharmacy preview showed «تعذّر الاتصال بالسيرفر» on the first
    // open of the payment step and loaded on the second tap. That tap is the
    // last place a customer should have to make: the screen retries once by
    // itself, and only a second failure reaches the screen.
    final flaky = _FlakyOnce(FakeStorePaymentRepository());
    final cubit = StorePaymentCubit(repository: flaky, eventBus: bus);
    addTearDown(cubit.close);

    await cubit.loadFor('u1', total: 100, orderNumber: 'SO-1');

    expect(flaky.failures, 1, reason: 'the first read failed and was retried');
    expect(cubit.state.status, StorePaymentStatus.ready);
    expect(cubit.state.methods, isNotEmpty);
  });

  test('a refusal the server meant is not retried', () async {
    final flaky = _FlakyOnce(FakeStorePaymentRepository(), code: 'not_found');
    final cubit = StorePaymentCubit(repository: flaky, eventBus: bus);
    addTearDown(cubit.close);

    await cubit.loadFor('u1', total: 100, orderNumber: 'SO-1');

    expect(flaky.calls, 1, reason: 'a 404 is the answer, not a hiccup');
    expect(cubit.state.status, StorePaymentStatus.failure);
  });
}

/// A repository whose first read fails, the way a cold backend or a slow
/// proxy fails: one exception, then the real repository answers.
class _FlakyOnce implements StorePaymentRepository {
  _FlakyOnce(this._inner, {this.code = 'server'});

  final StorePaymentRepository _inner;
  final String code;
  var failures = 0;
  var calls = 0;

  @override
  Future<List<StorePaymentMethod>> methods(String userId) async {
    calls++;
    if (failures == 0) {
      failures++;
      throw StorePaymentException(code, 'تعذّر الاتصال بالسيرفر. جرّب مرة تانية.');
    }
    return _inner.methods(userId);
  }

  @override
  Future<bool> cardOnline(String userId) => _inner.cardOnline(userId);

  @override
  Future<StorePaymentMethod> addCard(
    String userId, {
    required String brand,
    required String last4,
    required String expiry,
  }) => _inner.addCard(userId, brand: brand, last4: last4, expiry: expiry);

  @override
  Future<StorePaymentMethod> addWallet(String userId, {required String brand}) =>
      _inner.addWallet(userId, brand: brand);

  @override
  Future<void> remove(String userId, int methodId) =>
      _inner.remove(userId, methodId);

  @override
  Future<List<InstallmentPlan>> installments(double total) =>
      _inner.installments(total);

  @override
  Future<PaymentIntent> createIntent(
    String userId, {
    required String orderNumber,
    int? amountMinor,
    String? description,
  }) => _inner.createIntent(
    userId,
    orderNumber: orderNumber,
    amountMinor: amountMinor,
    description: description,
  );

  @override
  Future<PaymentIntent> intent(String userId, String intentId) =>
      _inner.intent(userId, intentId);
}
