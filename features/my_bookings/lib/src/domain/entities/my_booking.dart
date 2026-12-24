import '../../my_bookings_strings.dart';

/// The tabs of حجوزاتي (design b7).
enum MyBookingsTab { upcoming, past, canceled }

/// One booking in the list / detail (designs b7-b8).
final class MyBooking {
  const MyBooking({
    required this.id,
    required this.number,
    required this.serviceName,
    required this.specialistName,
    required this.venueName,
    required this.whenLabel,
    required this.status,
    required this.payNowEgp,
    required this.remainingEgp,
    this.serviceId = '',
    this.durationMin = 0,
    this.reviewed = false,
    this.address = '',
    this.badge,
    this.note,
    this.countdownHours,
    this.countdownMinutes,
    this.customerName = '',
    this.customerPhone = '',
    this.startsAt,
  });

  final String id;
  final String number;
  final String serviceName;
  final String specialistName;
  final String venueName;

  /// e.g. الجمعة ٢٧ نوفمبر — ٦:٠٠ م.
  final String whenLabel;

  /// "confirmed", "completed" or "canceled".
  final String status;
  final int payNowEgp;
  final int remainingEgp;
  final String address;

  /// Catalog service id (needed to reschedule); empty when unknown.
  final String serviceId;
  final int durationMin;

  /// True once the user rated this booking (backend flag).
  final bool reviewed;

  /// The chip override (e.g. بكرة); null falls back to [statusLabel].
  final String? badge;

  /// The footer line (e.g. قيمته ★★★★★ / اتلغى قبل الموعد بيوم).
  final String? note;
  final int? countdownHours;
  final int? countdownMinutes;

  /// The name and phone the server joins onto the booking, `customer:
  /// {name, phone}`. Empty when the answer carries neither; the screen draws
  /// a dash for it.
  final String customerName;
  final String customerPhone;

  /// The instant the booking starts, as the server reports it. Null for
  /// bookings the server saved without one; those fall back to their status.
  final DateTime? startsAt;

  MyBookingsTab get tab {
    switch (status) {
      case 'completed':
        return MyBookingsTab.past;
      case 'canceled':
        return MyBookingsTab.canceled;
    }
    // A confirmed booking whose start has passed is not upcoming any more:
    // it moves to السابقة instead of sitting at the top of قادمة for ever.
    final start = startsAt;
    if (start != null && start.isBefore(DateTime.now())) {
      return MyBookingsTab.past;
    }
    return MyBookingsTab.upcoming;
  }

  String get statusLabel => badge ?? statusText;

  /// The booking's state as a chip: مؤكد / مكتمل / ملغي. [badge] is a note
  /// about the timing ("بكرة"), never the state itself.
  String get statusText => switch (status) {
    'completed' => MyBookingsStrings.forAppLanguage.statusCompleted,
    'canceled' => MyBookingsStrings.forAppLanguage.statusCanceled,
    _ => MyBookingsStrings.forAppLanguage.statusConfirmed,
  };

  /// "حلاقة + ذقن — كريم عادل".
  String get title => '$serviceName — $specialistName';

  bool get cancelable => status == 'confirmed';

  /// Upcoming bookings can be moved once the service is known.
  bool get reschedulable => status == 'confirmed' && serviceId.isNotEmpty;

  /// Past bookings without a recorded review line can be rated.
  bool get rateable => status == 'completed' && !reviewed && note == null;

  int get totalEgp => payNowEgp + remainingEgp;
}
