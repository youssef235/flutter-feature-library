import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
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
