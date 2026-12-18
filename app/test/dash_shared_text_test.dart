import 'package:banna_app/ui/dash/shell.dart';
import 'package:flutter_test/flutter_test.dart';

/// The dashboard's shared text helpers (`dash/shell.dart`). Both admin page
/// families used to carry a private copy of each; the two `_day` copies did
/// not agree, so both shapes are pinned here: a later cleanup that merges them
/// fails this test instead of quietly changing what an owner reads.
void main() {
  group('orDash', () {
    test('an empty value reads as the dash', () {
      expect(orDash(''), '—');
    });

    test('anything the server sent comes back untouched', () {
      expect(orDash('٢٧ نوفمبر'), '٢٧ نوفمبر');
      expect(orDash(' '), ' ');
    });
  });

  group('dashIsoDay', () {
    test('an ISO instant is cut to its day, as the server wrote it', () {
      expect(dashIsoDay('2026-12-01T20:15:00Z'), '2026-12-01');
      expect(dashIsoDay('2026-12-01'), '2026-12-01');
    });

    test('a label the server already wrote is kept, trimmed', () {
      expect(dashIsoDay('  ١ ديسمبر  '), '١ ديسمبر');
    });

    test('empty is the dash', () {
      expect(dashIsoDay(''), '—');
      expect(dashIsoDay('   '), '—');
    });
  });

  group('dashDayLabel', () {
    test('an ISO instant is the Arabic day and month', () {
      expect(dashDayLabel('2026-12-01T20:15:00Z'), '١ ديسمبر');
      expect(dashDayLabel('2026-01-05T00:00:00Z'), '٥ يناير');
    });

    test('an instant that cannot be parsed keeps the text it was given', () {
      expect(dashDayLabel(''), '—');
      expect(dashDayLabel('١ ديسمبر'), '١ ديسمبر');
    });
  });

  test('the two day shapes stay different on purpose', () {
    const iso = '2026-12-01T20:15:00Z';
    expect(dashIsoDay(iso), '2026-12-01');
    expect(dashDayLabel(iso), '١ ديسمبر');
    expect(dashIsoDay(iso), isNot(dashDayLabel(iso)));
  });
}
