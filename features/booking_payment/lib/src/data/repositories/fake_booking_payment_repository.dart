import '../../domain/entities/deposit_intent.dart';
import '../../domain/repositories/booking_payment_repository.dart';

/// The deposit without a backend: the preview pays itself after [paysAfter],
/// so the whole screen can be walked through offline.
///
/// [amountMinor] stands in for the server's figure - the host passes the
/// deposit the confirmed booking carries. The real repository never receives
/// an amount.
final class FakeBookingPaymentRepository implements BookingPaymentRepository {
  FakeBookingPaymentRepository({
    required this.amountMinor,
    this.paysAfter = const Duration(seconds: 2),
    this.currency = 'EGP',
  });

  int amountMinor;
  final Duration paysAfter;
  final String currency;

  /// Points the fake at the deposit the booking was confirmed with.
  void bindAmount(int minor) => amountMinor = minor;

  final Map<String, DateTime> _created = {};
  var _next = 0;

  @override
  Future<DepositIntent> createDepositIntent(
    String userId, {
    required String bookingNumber,
  }) async {
    _next += 1;
    final id = 'pi-fake-$_next';
    _created[id] = DateTime.now();
    return DepositIntent(
      id: id,
      amountMinor: amountMinor,
      currency: currency,
      status: DepositIntentStatus.pending,
      checkoutUrl: 'https://example.invalid/pay/$id',
    );
  }

  @override
  Future<DepositIntent> intent(String userId, String intentId) async {
    final started = _created[intentId];
    final paid =
        started != null && DateTime.now().difference(started) >= paysAfter;
    return DepositIntent(
      id: intentId,
      amountMinor: amountMinor,
      currency: currency,
      status: paid ? DepositIntentStatus.paid : DepositIntentStatus.pending,
      checkoutUrl: 'https://example.invalid/pay/$intentId',
    );
  }
}
