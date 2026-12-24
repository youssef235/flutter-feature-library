import '../../booking_reminders_strings.dart';

/// ٣ تذكيرات / ٢ تذكير style label (design b9), in the app's own language.
String remindersCountLabel(int count, {BookingRemindersStrings? strings}) =>
    (strings ?? BookingRemindersStrings.forAppLanguage).count(count);
