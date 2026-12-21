import 'package:feature_booking_flow/feature_booking_flow.dart';
import 'package:flutter_test/flutter_test.dart';

/// One way to write a booking's time, so no two screens disagree.
void main() {
  test('a morning slot keeps its word', () {
    expect(
      flowArabicSlot('ثلاثاء ٢٢ ديسمبر', '١١:٠٠', 'morning'),
      'ثلاثاء ٢٢ ديسمبر — ١١:٠٠ صباحًا',
    );
  });

  test('a night slot keeps its word', () {
    expect(
      flowArabicSlot('ثلاثاء ٢٢ ديسمبر', '٦:٠٠', 'night'),
      'ثلاثاء ٢٢ ديسمبر — ٦:٠٠ مساءً',
    );
  });

  test('noon is written ظهرًا, never صباحًا', () {
    // Measured live: the confirm step wrote «١٢:٠٠ صباحًا» for a slot the app
    // itself reads as noon when it builds the booking's start instant.
    expect(
      flowArabicSlot('أربعاء ٢٣ ديسمبر', '١٢:٠٠', 'morning'),
      'أربعاء ٢٣ ديسمبر — ١٢:٠٠ ظهرًا',
    );
  });

  test("the server's own word wins when it sends one", () {
    expect(
      flowArabicSlot('أربعاء ٢٣ ديسمبر', '١٢:٠٠', 'morning', periodLabel: 'الضهر'),
      'أربعاء ٢٣ ديسمبر — ١٢:٠٠ الضهر',
    );
  });
}
