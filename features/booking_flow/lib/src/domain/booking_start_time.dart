/// The machine-readable start of a booking, built from what the flow already
/// holds: the day's `dateId` (`yyyy-MM-dd`) and the slot's Arabic label
/// («٥:٣٠ م»). The backend takes an ISO-8601 instant with an offset and does
/// no Arabic parsing of its own, so the app hands it one — or nothing.
///
/// When the label does not settle the time (an hour with no ص/م marker and no
/// period, or ١٢ with a night period), the answer is null: the booking is
/// still saved, it just gets no reminders. A guessed instant would be worse
/// than none — it would page the customer at the wrong hour.
library;

const _arabicIndicZero = 0x0660;
const _extendedArabicZero = 0x06F0;

/// Turns the Arabic-Indic digits in [input] into ASCII ones.
String _asciiDigits(String input) {
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    if (rune >= _arabicIndicZero && rune <= _arabicIndicZero + 9) {
      buffer.writeCharCode(0x30 + (rune - _arabicIndicZero));
    } else if (rune >= _extendedArabicZero && rune <= _extendedArabicZero + 9) {
      buffer.writeCharCode(0x30 + (rune - _extendedArabicZero));
    } else {
      buffer.writeCharCode(rune);
    }
  }
  return buffer.toString();
}

final _clock = RegExp(r'(\d{1,2})\s*:\s*(\d{2})');

/// A Latin am/pm marker, on its own word: «pm» in «4:00 PM», not the letters
/// inside another word.
final _latinPm = RegExp(r'(?<![a-z])pm(?![a-z])');
final _latinAm = RegExp(r'(?<![a-z])am(?![a-z])');

/// The local start of a booking, or null when it cannot be read exactly.
///
/// [timeLabel] is the label the slot carries; [period] is the server's
/// morning/night word, used only when the label itself has no marker.
DateTime? bookingStartsAt({
  required String dateId,
  required String timeLabel,
  String period = '',
}) {
  final day = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(dateId.trim());
  if (day == null) return null;
  final year = int.parse(day.group(1)!);
  final month = int.parse(day.group(2)!);
  final dayNum = int.parse(day.group(3)!);

  final label = _asciiDigits(timeLabel);
  final clock = _clock.firstMatch(label);
  if (clock == null) return null;
  final hour = int.parse(clock.group(1)!);
  final minute = int.parse(clock.group(2)!);
  if (hour > 12 || minute > 59) return null;

  // The label carries its own marker in the language it was written in. A
  // Latin one is read before the slot's period, or «4:00 AM» on a night slot
  // would be taken for four in the afternoon.
  final latinPm = _latinPm.hasMatch(label.toLowerCase());
  final latinAm = _latinAm.hasMatch(label.toLowerCase());
  final markedPm = label.contains('م') || latinPm;
  final markedAm = label.contains('ص') || latinAm;
  final bool isPm;
  if (markedPm && !markedAm) {
    isPm = true;
  } else if (markedAm && !markedPm) {
    isPm = false;
  } else if (!markedPm && !markedAm) {
    if (period == 'night') {
      isPm = true;
    } else if (period == 'morning') {
      isPm = false;
    } else {
      return null;
    }
  } else {
    return null;
  }

  final int hour24;
  if (hour == 12) {
    // ١٢ ص is noon in the labels the app shows; ١٢ م is ambiguous (midnight
    // or noon), so it is left unread rather than guessed. A Latin «12 PM» is
    // not ambiguous: it is noon, the same instant «١٢ ص» names.
    if (isPm && !latinPm) return null;
    hour24 = 12;
  } else {
    hour24 = isPm ? hour + 12 : hour;
  }
  return DateTime(year, month, dayNum, hour24, minute);
}

String _two(int value) => value.toString().padLeft(2, '0');

/// ISO-8601 with the device's offset for that instant, e.g.
/// `2026-12-22T17:30:00+02:00`. The backend rejects a value without an
/// offset, so the offset is always written.
String isoWithOffset(DateTime local) {
  final offset = local.timeZoneOffset;
  final sign = offset.isNegative ? '-' : '+';
  final hours = _two(offset.inHours.abs());
  final minutes = _two(offset.inMinutes.abs() % 60);
  return '${local.year.toString().padLeft(4, '0')}-${_two(local.month)}-'
      '${_two(local.day)}T${_two(local.hour)}:${_two(local.minute)}:00'
      '$sign$hours:$minutes';
}

/// The `startsAt` the booking request carries, or null when the slot's time
/// cannot be read exactly.
String? bookingStartsAtIso({
  required String dateId,
  required String timeLabel,
  String period = '',
}) {
  final start = bookingStartsAt(
    dateId: dateId,
    timeLabel: timeLabel,
    period: period,
  );
  return start == null ? null : isoWithOffset(start);
}
