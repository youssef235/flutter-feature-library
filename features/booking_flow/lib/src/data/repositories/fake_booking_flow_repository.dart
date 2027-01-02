import '../../domain/entities/booking_availability.dart';
import '../../domain/entities/booking_settings.dart';
import '../../domain/entities/confirmed_booking.dart';
import '../../domain/repositories/booking_flow_repository.dart';

/// Offline booking flow seeded with the design's exact availability
/// (b4-b5: خميس ٢٦ .. اثنين ٣٠, الجمعة ٢٧ has the design's ٩ slots).
/// Confirms locally with the same deposit math as the backend
/// (٢٥٪ rounded). Mirrors the backend seeder.
final class FakeBookingFlowRepository implements BookingFlowRepository {
  /// Lets a test pin the owner's payment settings.
  FakeBookingFlowRepository({
    this.settingsOverride,
    this.customerPhoneValue = '01000000000',
  });

  final BookingSettings? settingsOverride;

  /// The number the fake account holds; null is a customer who never added
  /// one, which is the case the confirmation screen has to refuse.
  String? customerPhoneValue;

  static const _delay = Duration(milliseconds: 50);

  final Map<String, List<ConfirmedBooking>> _confirmed = {};
  int _nextId = 1;

  @override
  Future<BookingSettings> settings() async =>
      settingsOverride ?? BookingSettings.defaults;

  @override
  Future<String?> customerPhone(String userId) async => customerPhoneValue;

  @override
  Future<void> saveCustomerPhone(String userId, String phone) async {
    customerPhoneValue = phone;
  }

  static BookingSlot _slot(String timeLabel, String period, bool available) =>
      BookingSlot(timeLabel: timeLabel, period: period, available: available);

  static const _friday = BookingDay(
    dateId: '2026-11-27',
    weekdayLabel: 'جمعة',
    dayNum: '٢٧',
    closed: false,
    availableCount: 6,
    slots: [], // replaced below; const lists cannot nest the helper
  );

  static final _days = [
    BookingDay(
      dateId: '2026-11-26',
      weekdayLabel: 'خميس',
      dayNum: '٢٦',
      closed: false,
      availableCount: 3,
      slots: [
        _slot('١٠:٠٠', 'morning', true),
        _slot('١١:٠٠', 'morning', false),
        _slot('٤:٠٠', 'night', true),
        _slot('٥:٠٠', 'night', true),
      ],
    ),
    BookingDay(
      dateId: _friday.dateId,
      weekdayLabel: _friday.weekdayLabel,
      dayNum: _friday.dayNum,
      closed: false,
      availableCount: 6,
      slots: [
        _slot('١٠:٠٠', 'morning', false),
        _slot('١١:٠٠', 'morning', true),
        _slot('١٢:٠٠', 'morning', true),
        _slot('٤:٠٠', 'night', true),
        _slot('٥:٠٠', 'night', false),
        _slot('٦:٠٠', 'night', true),
        _slot('٧:٠٠', 'night', true),
        _slot('٨:٠٠', 'night', false),
        _slot('٩:٠٠', 'night', true),
      ],
    ),
    BookingDay(
      dateId: '2026-11-28',
      weekdayLabel: 'سبت',
      dayNum: '٢٨',
      closed: false,
      availableCount: 3,
      slots: [
        _slot('١١:٠٠', 'morning', true),
        _slot('١٢:٠٠', 'morning', true),
        _slot('٥:٠٠', 'night', true),
        _slot('٦:٠٠', 'night', false),
      ],
    ),
    BookingDay(
      dateId: '2026-11-29',
      weekdayLabel: 'أحد',
      dayNum: '٢٩',
      closed: false,
      availableCount: 2,
      slots: [_slot('١٠:٠٠', 'morning', true), _slot('٤:٠٠', 'night', true)],
    ),
    const BookingDay(
      dateId: '2026-11-30',
      weekdayLabel: 'اثنين',
      dayNum: '٣٠',
      closed: true,
      availableCount: 0,
      slots: [],
    ),
  ];

  @override
  Future<BookingAvailability> availability(String serviceId) async {
    await Future<void>.delayed(_delay);
    // The demo availability is generic; every catalog demo service id gets
    // the same seeded days so the preview's booking flow is walkable from
    // any service or specialist. Unknown ids still fail honestly.
    const known = {
      'bsvc-haircut',
      'bsvc-full-package',
      'bsvc-dental-checkup',
      'bsvc-training-session',
    };
    if (!known.contains(serviceId)) {
      throw const BookingFlowException('not_found', 'هذه الخدمة غير موجودة');
    }
    return BookingAvailability(
      serviceId: serviceId,
      monthLabel: 'نوفمبر ٢٠٢٦',
      weekdays: const [
        'أحد',
        'اثنين',
        'ثلاثاء',
        'أربعاء',
        'خميس',
        'جمعة',
        'سبت',
      ],
      days: _days,
      closedNote: 'يوم السبت ٣٠ الصالون مقفول — إجازة أسبوعية',
    );
  }

  @override
  Future<ConfirmedBooking> confirm(
    String userId, {
    required String serviceId,
    required String packageName,
    required String specialistName,
    required String venueName,
    required String dateId,
    required String dateLabel,
    required String timeLabel,
    required int durationMin,
    required int priceEgp,
    required String paymentChoice,
    String? startsAt,
  }) async {
    await Future<void>.delayed(_delay);
    final availability = await this.availability(serviceId);
    final day = availability.days.where((d) => d.dateId == dateId).firstOrNull;
    if (day == null) {
      throw const BookingFlowException('not_found', 'هذا اليوم غير متاح للحجز');
    }
    if (day.closed) {
      throw const BookingFlowException('day_closed', 'هذا اليوم إجازة');
    }
    final slot = day.slots.where((s) => s.timeLabel == timeLabel).firstOrNull;
    if (slot == null) {
      throw const BookingFlowException('not_found', 'هذا الموعد غير موجود');
    }
    if (!slot.available) {
      throw const BookingFlowException(
        'slot_taken',
        'هذا الموعد محجوز من قبل',
      );
    }
    final deposit = (priceEgp * 0.25).round();
    final payNow = paymentChoice == 'full' ? priceEgp : deposit;
    final booking = ConfirmedBooking(
      id: 'bk-fake-${_nextId++}',
      serviceId: serviceId,
      serviceName: packageName,
      specialistName: specialistName,
      venueName: venueName,
      dateId: dateId,
      dateLabel: dateLabel,
      timeLabel: timeLabel,
      period: slot.period,
      durationMin: durationMin,
      priceEgp: priceEgp,
      paymentChoice: paymentChoice,
      payNowEgp: payNow,
      remainingEgp: priceEgp - payNow,
      status: 'confirmed',
    );
    _confirmed.putIfAbsent(userId, () => []).insert(0, booking);
    return booking;
  }

  @override
  Future<void> reschedule(
    String userId, {
    required String bookingId,
    required String dateId,
    required String dateLabel,
    required String timeLabel,
  }) async {
    await Future<void>.delayed(_delay);
    final days = _days;
    final day = days.where((d) => d.dateId == dateId).firstOrNull;
    if (day == null) {
      throw const BookingFlowException('not_found', 'هذا اليوم غير متاح للحجز');
    }
    if (day.closed) {
      throw const BookingFlowException('day_closed', 'هذا اليوم إجازة');
    }
    final slot = day.slots.where((s) => s.timeLabel == timeLabel).firstOrNull;
    if (slot == null) {
      throw const BookingFlowException('not_found', 'هذا الموعد غير موجود');
    }
    if (!slot.available) {
      throw const BookingFlowException(
        'slot_taken',
        'هذا الموعد محجوز من قبل',
      );
    }
  }
}
