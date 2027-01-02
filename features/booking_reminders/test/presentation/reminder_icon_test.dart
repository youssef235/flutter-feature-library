import 'package:feature_booking_reminders/feature_booking_reminders.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('a reminder glyph follows the title in either language', () {
    expect(reminderIcon('حلاقة'), Icons.content_cut);
    expect(reminderIcon('Haircut'), Icons.content_cut);
    expect(reminderIcon('Dental check-up'), Icons.calendar_month_outlined);
  });
}
