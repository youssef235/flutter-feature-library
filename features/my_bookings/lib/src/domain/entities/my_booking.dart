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
    this.address = '',
    this.badge,
    this.note,
    this.countdownHours,
    this.countdownMinutes,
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

  /// The chip override (e.g. بكرة); null falls back to [statusLabel].
  final String? badge;

  /// The footer line (e.g. قيمته ★★★★★ / اتلغى قبل الموعد بيوم).
  final String? note;
  final int? countdownHours;
  final int? countdownMinutes;

  MyBookingsTab get tab => switch (status) {
        'completed' => MyBookingsTab.past,
        'canceled' => MyBookingsTab.canceled,
        _ => MyBookingsTab.upcoming,
      };

  String get statusLabel => badge ?? switch (status) {
        'completed' => 'اتعمل',
        'canceled' => 'اتلغى',
        _ => 'قادم',
      };

  /// "حلاقة + ذقن — كريم عادل".
  String get title => '$serviceName — $specialistName';

  bool get cancelable => status == 'confirmed';
}
