/// One time slot on a booking day (design b5).
final class BookingSlot {
  const BookingSlot({
    required this.timeLabel,
    required this.period,
    required this.available,
    this.periodLabel = '',
  });

  final String timeLabel;

  /// "morning" (الصبح) or "night" (بليل).
  final String period;

  /// The server's own word for the half of the day («ظهرًا») when it sends
  /// one. Empty means the app words [period] itself.
  final String periodLabel;
  final bool available;

  @override
  bool operator ==(Object other) =>
      other is BookingSlot &&
      other.timeLabel == timeLabel &&
      other.period == period &&
      other.available == available;

  @override
  int get hashCode => Object.hash(timeLabel, period, available);
}

/// One day in the booking calendar/strip (designs b4-b5).
final class BookingDay {
  const BookingDay({
    required this.dateId,
    required this.weekdayLabel,
    required this.dayNum,
    required this.closed,
    required this.availableCount,
    required this.slots,
  });

  final String dateId;
  final String weekdayLabel;
  final String dayNum;
  final bool closed;
  final int availableCount;
  final List<BookingSlot> slots;

  @override
  bool operator ==(Object other) =>
      other is BookingDay &&
      other.dateId == dateId &&
      other.weekdayLabel == weekdayLabel &&
      other.dayNum == dayNum &&
      other.closed == closed &&
      other.availableCount == availableCount;

  @override
  int get hashCode =>
      Object.hash(dateId, weekdayLabel, dayNum, closed, availableCount);
}

/// The availability bundle for one service (designs b4-b5).
final class BookingAvailability {
  const BookingAvailability({
    required this.serviceId,
    required this.monthLabel,
    required this.weekdays,
    required this.days,
    required this.closedNote,
  });

  final String serviceId;
  final String monthLabel;
  final List<String> weekdays;
  final List<BookingDay> days;
  final String closedNote;

  /// The design's default pick: الجمعة ٢٧, the fullest open day.
  BookingDay get defaultDay {
    final open = days.where((d) => !d.closed && d.availableCount > 0);
    if (open.isEmpty) return days.first;
    return open.reduce((a, b) => b.availableCount > a.availableCount ? b : a);
  }
}
