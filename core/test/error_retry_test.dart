import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  friendlyErrorTests();
  testWidgets('ErrorRetry shows the message and calls onRetry on tap', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ErrorRetry(message: 'تعذّر التحميل', onRetry: () => taps++),
        ),
      ),
    );
    expect(find.text('تعذّر التحميل'), findsOneWidget);
    expect(find.text('إعادة المحاولة'), findsOneWidget);
    await tester.tap(find.byKey(const Key('error-retry')));
    expect(taps, 1);
  });
}

void friendlyErrorTests() {
  group('friendlyError', () {
    test('Arabic passes through', () {
      expect(friendlyError('تعذّر الاتصال'), 'تعذّر الاتصال');
    });
    test('raw English server text never reaches the user', () {
      expect(
        friendlyError('This token type cannot use this route.'),
        'الخدمة دي مش متاحة لحسابك دلوقتي.',
      );
      expect(friendlyError('Internal Server Error'), contains('حصل خطأ'));
      expect(friendlyError(null), contains('حصل خطأ'));
    });
  });
}
