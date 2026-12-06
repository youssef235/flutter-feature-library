import 'package:banna_app/pages/labels.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('appsLabel', () {
    test('uses the agreed noun forms', () {
      expect(appsLabel(1), 'طھط·ط¨ظٹظ‚ ظˆط§ط­ط¯');
      expect(appsLabel(2), 'طھط·ط¨ظٹظ‚ظٹظ†');
      for (var n = 3; n <= 10; n++) {
        expect(appsLabel(n), 'طھط·ط¨ظٹظ‚ط§طھ');
      }
      expect(appsLabel(11), 'طھط·ط¨ظٹظ‚');
      expect(appsLabel(25), 'طھط·ط¨ظٹظ‚');
    });

    test('does not use Arabic-Indic digits', () {
      for (final n in [3, 10, 11, 25]) {
        expect(appsLabel(n), isNot(matches(RegExp(r'[\u0660-\u0669]'))));
      }
    });
  });

  group('screensLabel', () {
    test('uses the agreed noun forms', () {
      expect(screensLabel(1), 'ط´ط§ط´ط© ظˆط§ط­ط¯ط©');
      expect(screensLabel(2), 'ط´ط§ط´طھظٹظ†');
      for (var n = 3; n <= 10; n++) {
        expect(screensLabel(n), '$n ط´ط§ط´ط§طھ');
      }
      expect(screensLabel(11), '11 ط´ط§ط´ط©');
      expect(screensLabel(25), '25 ط´ط§ط´ط©');
    });

    test('uses Latin digits in counted forms', () {
      for (final n in [3, 10, 11, 25]) {
        final label = screensLabel(n);
        expect(label, contains('$n'));
        expect(label, isNot(matches(RegExp(r'[\u0660-\u0669]'))));
      }
    });
  });
}


