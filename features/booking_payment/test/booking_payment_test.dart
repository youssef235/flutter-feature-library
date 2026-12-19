import 'package:app_core/app_core.dart';
import 'package:feature_booking_payment/feature_booking_payment.dart';
import 'package:flutter_test/flutter_test.dart';

FakeBookingPaymentRepository _server({
  int amountMinor = 3000,
  Duration paysAfter = const Duration(seconds: 2),
}) => FakeBookingPaymentRepository(
  amountMinor: amountMinor,
  paysAfter: paysAfter,
);

/// The server's answer for a booking whose deposit is zero (AMOUNT_INVALID).
final class _NoDepositOnServer implements BookingPaymentRepository {
  const _NoDepositOnServer();

  @override
  Future<DepositIntent> createDepositIntent(
    String userId, {
    required String bookingNumber,
  }) async => throw const BookingPaymentException(
    'amount_invalid',
    'الحجز ده مش عليه عربون، مفيش مبلغ يتدفع',
  );

  @override
  Future<DepositIntent> intent(String userId, String intentId) async =>
      throw const BookingPaymentException('amount_invalid', 'no deposit');
}

void main() {
  late EventBus bus;
  setUp(() => bus = EventBus());
  tearDown(() => bus.dispose());

  test('the deposit charged is the server figure on the booking', () async {
    final cubit = BookingPaymentCubit(
      repository: _server(paysAfter: const Duration(milliseconds: 10)),
      eventBus: bus,
      pollInterval: const Duration(milliseconds: 5),
    );
    addTearDown(cubit.close);
    final paid = <BookingDepositPaid>[];
    bus.on<BookingDepositPaid>().listen(paid.add);

    await cubit.loadFor(
      'u1',
      bookingNumber: 'bk-1',
      payNowEgp: 30,
      remainingEgp: 90,
    );
    expect(cubit.state.status, BookingPaymentStatus.ready);
    await cubit.pay();
    await Future<void>.delayed(const Duration(milliseconds: 80));

    expect(cubit.state.status, BookingPaymentStatus.paid);
    expect(paid, hasLength(1));
    expect(paid.single.amountMinor, 3000);
    expect(paid.single.bookingNumber, 'bk-1');
  });

  test('an intent that disagrees with the booking is never paid', () async {
    final cubit = BookingPaymentCubit(
      repository: _server(amountMinor: 9900),
      eventBus: bus,
      pollInterval: const Duration(milliseconds: 5),
    );
    addTearDown(cubit.close);
    var checkout = 0;
    bus.on<BookingDepositCheckoutRequested>().listen((_) => checkout++);

    await cubit.loadFor('u1', bookingNumber: 'bk-2', payNowEgp: 30);
    await cubit.pay();

    expect(cubit.state.status, BookingPaymentStatus.amountMismatch);
    expect(checkout, 0, reason: 'the gateway is never opened on a mismatch');
  });

  test('a booking with no deposit says so instead of charging', () async {
    final cubit = BookingPaymentCubit(
      repository: _server(amountMinor: 0),
      eventBus: bus,
    );
    addTearDown(cubit.close);
    await cubit.loadFor('u1', bookingNumber: 'bk-3', payNowEgp: 0);
    expect(cubit.state.status, BookingPaymentStatus.nothingToPay);
  });

  test('a server that says AMOUNT_INVALID is an answer, not a failure', () async {
    final cubit = BookingPaymentCubit(
      repository: const _NoDepositOnServer(),
      eventBus: bus,
      pollInterval: const Duration(milliseconds: 5),
    );
    addTearDown(cubit.close);
    var checkout = 0;
    bus.on<BookingDepositCheckoutRequested>().listen((_) => checkout++);

    await cubit.loadFor('u1', bookingNumber: 'bk-4', payNowEgp: 30);
    await cubit.pay();

    expect(cubit.state.status, BookingPaymentStatus.nothingToPay);
    expect(checkout, 0, reason: 'the gateway never opens without a deposit');
  });
}
