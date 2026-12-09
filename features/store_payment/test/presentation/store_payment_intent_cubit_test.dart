import 'package:app_core/app_core.dart';
import 'package:feature_store_payment/feature_store_payment.dart';
import 'package:flutter_test/flutter_test.dart';

/// Counts reads so a test can prove polling stopped.
final class _CountingRepository implements StorePaymentRepository {
  _CountingRepository(this._inner);

  final FakeStorePaymentRepository _inner;
  var reads = 0;
  var creates = 0;

  @override
  Future<bool> cardOnline(String userId) => _inner.cardOnline(userId);

  @override
  Future<PaymentIntent> createIntent(
    String userId, {
    required String orderNumber,
    int? amountMinor,
    String? description,
  }) {
    creates++;
    return _inner.createIntent(
      userId,
      orderNumber: orderNumber,
      amountMinor: amountMinor,
      description: description,
    );
  }

  @override
  Future<PaymentIntent> intent(String userId, String intentId) {
    reads++;
    return _inner.intent(userId, intentId);
  }

  @override
  Future<List<StorePaymentMethod>> methods(String userId) =>
      _inner.methods(userId);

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
}

void main() {
  late FakeStorePaymentRepository fake;
  late _CountingRepository repository;
  late EventBus bus;
  late StorePaymentCubit cubit;

  setUp(() {
    fake = FakeStorePaymentRepository();
    repository = _CountingRepository(fake);
    bus = EventBus();
    cubit = StorePaymentCubit(
      repository: repository,
      eventBus: bus,
      pollInterval: const Duration(milliseconds: 10),
      pollTimeout: const Duration(milliseconds: 120),
    );
  });

  tearDown(() => cubit.close());

  test('creating an intent asks the host to open the checkout url', () async {
    await cubit.loadFor('u1', total: 250);
    final requested = bus.on<PaymentCheckoutRequested>().first;

    await cubit.startCheckout(orderNumber: 'SO-1', amountMinor: 25000);
    final event = await requested;

    expect(event.checkoutUrl, startsWith('http'));
    expect(event.intentId, cubit.state.intent?.id);

    expect(repository.creates, 1);
    expect(cubit.state.intent?.amountMinor, 25000);
    expect(cubit.state.phase, PaymentIntentPhase.waiting);
  });

  test('a paid intent stops the polling and shows success', () async {
    await cubit.loadFor('u1', total: 250);
    await cubit.startCheckout(orderNumber: 'SO-1', amountMinor: 25000);
    final id = cubit.state.intent!.id;

    fake.settle(id, PaymentIntentStatus.paid);
    await Future<void>.delayed(const Duration(milliseconds: 40));

    expect(cubit.state.phase, PaymentIntentPhase.paid);
    expect(cubit.state.intent?.isFinal, isTrue);
    final reads = repository.reads;
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(repository.reads, reads, reason: 'polling stopped at a final state');
  });

  test('a failed intent shows failure', () async {
    await cubit.loadFor('u1', total: 250);
    await cubit.startCheckout(orderNumber: 'SO-1', amountMinor: 25000);
    fake.settle(cubit.state.intent!.id, PaymentIntentStatus.failed);
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(cubit.state.phase, PaymentIntentPhase.failed);
  });

  test('a canceled intent is an ending, not an error', () async {
    await cubit.loadFor('u1', total: 250);
    await cubit.startCheckout(orderNumber: 'SO-1', amountMinor: 25000);
    fake.settle(cubit.state.intent!.id, PaymentIntentStatus.canceled);
    await Future<void>.delayed(const Duration(milliseconds: 40));
    expect(cubit.state.phase, PaymentIntentPhase.canceled);
    expect(cubit.state.intentError, isNull);
  });

  test('a pending intent stops at the deadline', () async {
    await cubit.loadFor('u1', total: 250);
    await cubit.startCheckout(orderNumber: 'SO-1', amountMinor: 25000);
    await Future<void>.delayed(const Duration(milliseconds: 200));
    expect(cubit.state.phase, PaymentIntentPhase.timedOut);
  });

  test('closing the screen stops the reads', () async {
    await cubit.loadFor('u1', total: 250);
    await cubit.startCheckout(orderNumber: 'SO-1', amountMinor: 25000);
    await Future<void>.delayed(const Duration(milliseconds: 15));
    cubit.stopPolling();
    final reads = repository.reads;
    await Future<void>.delayed(const Duration(milliseconds: 60));
    expect(repository.reads, reads);
  });

  test('reopening the screen clears the previous attempt', () async {
    await cubit.loadFor('u1', total: 250);
    await cubit.startCheckout(orderNumber: 'SO-1', amountMinor: 0);
    expect(cubit.state.intentError, isNotNull);

    await cubit.loadFor('u1', total: 250);

    expect(cubit.state.intent, isNull);
    expect(cubit.state.phase, PaymentIntentPhase.none);
    expect(cubit.state.intentError, isNull);
  });

  test('a refused amount shows an Arabic message and no intent', () async {
    await cubit.loadFor('u1', total: 250);
    await cubit.startCheckout(orderNumber: 'SO-1', amountMinor: 0);
    expect(cubit.state.intent, isNull);
    expect(cubit.state.phase, PaymentIntentPhase.none);
    expect(cubit.state.intentError, contains('أكبر من صفر'));
  });
}
