import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  friendlyErrorTests();
  semanticColorsTests();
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

    test('an English app never reads the server\'s Arabic', () {
      addTearDown(AppMoney.reset);
      AppMoney.apply(languageCode: 'en');

      // The backend answers in Arabic; this app's reader does not.
      expect(
        friendlyError('هذا غير موجود'),
        contains('Something went wrong'),
      );
      expect(friendlyError(null), contains('Something went wrong'));
      expect(friendlyError('Item not found'), contains("can't find"));
      expect(friendlyError('Read timed out'), contains('took too long'));
      expect(
        friendlyError('This token type cannot use this route.'),
        contains('not available to your account'),
      );
    });
  });
}

void semanticColorsTests() {
  test('semantic colors keep the values screens already used', () {
    expect(SemanticColors.danger, const Color(0xFFF87171));
    expect(SemanticColors.success, const Color(0xFF34D399));
    expect(SemanticColors.successSoft, const Color(0xFF4ADE80));
    expect(SemanticColors.warning, const Color(0xFFFBBF24));
  });
}
