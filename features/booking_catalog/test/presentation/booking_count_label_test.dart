import 'package:feature_booking_catalog/src/presentation/widgets/booking_format.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a Latin suffix count comes back Arabic', () {
    // Measured live: the specialist profile read «٢٫٤K حجز» — a Latin K in an
    // Arabic screen, straight from the server.
    expect(bookingCountLabel('2.4K'), '٢٫٤ ألف');
    expect(bookingCountLabel('2K'), '٢ ألف');
    expect(bookingCountLabel('10K'), '١٠ آلاف');
    expect(bookingCountLabel('12.5K'), '١٢٫٥ ألف');
    expect(bookingCountLabel('1200'), '١٫٢ ألف');
    expect(bookingCountLabel('980'), '٩٨٠');
    expect(bookingCountLabel('1.2M'), '١٫٢ مليون');
    // What the server really sends: Arabic digits, Latin suffix.
    expect(bookingCountLabel('٢٫٤K'), '٢٫٤ ألف');
    expect(bookingCountLabel('١٠K'), '١٠ آلاف');
    expect(bookingCountLabel('١٢٠٠'), '١٫٢ ألف');
  });

  test('a label that is already Arabic or free text is left alone', () {
    expect(bookingCountLabel('٢٫٤ ألف'), '٢٫٤ ألف');
    expect(bookingCountLabel('كتير'), 'كتير');
    expect(bookingCountLabel(''), '');
  });
}
