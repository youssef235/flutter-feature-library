import '../../domain/entities/my_booking.dart';
import '../../domain/repositories/my_bookings_repository.dart';

/// Offline my bookings seeded with the design's four bookings (b7) and
/// the b8 detail data. Cancel works locally like the backend.
final class FakeMyBookingsRepository implements MyBookingsRepository {
  static const _delay = Duration(milliseconds: 50);

  final List<MyBooking> _items = [
    const MyBooking(
      id: 'bk-1024',
      serviceId: 'bsvc-haircut',
      durationMin: 45,
      number: 'BK-1024',
      serviceName: 'حلاقة + ذقن',
      specialistName: 'كريم عادل',
      venueName: 'صالون إليجانس — الدقي',
      whenLabel: 'الجمعة ٢٧ نوفمبر — ٦:٠٠ م',
      status: 'confirmed',
      badge: 'بكرة',
      payNowEgp: 30,
      remainingEgp: 90,
      address: '١٢ ش التحرير، الدقي',
      countdownHours: 26,
      countdownMinutes: 14,
      customerName: 'محمد سيد',
      customerPhone: '01012345678',
    ),
    const MyBooking(
      id: 'bk-1025',
      serviceId: 'bsvc-dental',
      durationMin: 30,
      number: 'BK-1025',
      serviceName: 'كشف أسنان',
      specialistName: 'د. مريم سعيد',
      venueName: 'عيادة سمايل كير — المهندسين',
      whenLabel: 'الأحد ٢٩ نوفمبر — ١٢:٣٠ م',
      status: 'confirmed',
      payNowEgp: 100,
      remainingEgp: 300,
      address: 'المهندسين',
    ),
    const MyBooking(
      id: 'bk-0990',
      number: 'BK-0990',
      serviceName: 'حلاقة عادية',
      specialistName: 'كريم عادل',
      venueName: 'صالون إليجانس — الدقي',
      whenLabel: '١٣ نوفمبر — ٥:٠٠ م',
      status: 'completed',
      payNowEgp: 0,
      remainingEgp: 0,
      note: 'قيمته ★★★★★',
    ),
    const MyBooking(
      id: 'bk-0975',
      number: 'BK-0975',
      serviceName: 'جلسة تدريب',
      specialistName: 'كابتن سيف',
      venueName: 'جيم فيتنس',
      whenLabel: '٨ نوفمبر — ٧:٠٠ م',
      status: 'canceled',
      payNowEgp: 0,
      remainingEgp: 0,
      note: 'أُلغي قبل الموعد بيوم',
    ),
  ];

  MyBooking _find(String bookingId) {
    final i = _items.indexWhere((b) => b.id == bookingId);
    if (i < 0) {
      throw const MyBookingsException('not_found', 'هذا الحجز غير موجود');
    }
    return _items[i];
  }

  @override
  Future<List<MyBooking>> list(String userId) async {
    await Future<void>.delayed(_delay);
    return List.unmodifiable(_items);
  }

  @override
  Future<MyBooking> detail(String userId, String bookingId) async {
    await Future<void>.delayed(_delay);
    return _find(bookingId);
  }

  @override
  Future<MyBooking> cancel(String userId, String bookingId) async {
    await Future<void>.delayed(_delay);
    final b = _find(bookingId);
    if (!b.cancelable) {
      throw const MyBookingsException(
        'not_cancelable',
        'لا يمكن إلغاء هذا الحجز',
      );
    }
    final canceled = MyBooking(
      id: b.id,
      number: b.number,
      serviceName: b.serviceName,
      specialistName: b.specialistName,
      venueName: b.venueName,
      whenLabel: b.whenLabel,
      status: 'canceled',
      payNowEgp: b.payNowEgp,
      remainingEgp: b.remainingEgp,
      address: b.address,
      note: 'تم إلغاء الحجز',
    );
    _items[_items.indexWhere((x) => x.id == bookingId)] = canceled;
    return canceled;
  }
}
