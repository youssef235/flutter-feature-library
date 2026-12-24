import 'package:app_core/app_core.dart';
import 'package:feature_theme_mode/feature_theme_mode.dart';
import 'package:feature_theme_mode/src/presentation/theme_mode_screen.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the appearance screen speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; this screen used to answer in
    // Arabic whatever that choice said: the title, the three options and the
    // back control's name.
    AppMoney.apply(languageCode: 'en');
    addTearDown(AppMoney.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: ThemeModeScreen(
          mode: ValueNotifier(AppearanceMode.system),
          onSelect: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Appearance'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
    expect(find.text('Dark'), findsOneWidget);
    expect(find.text('Follow the device'), findsOneWidget);
    for (final arabic in ['المظهر', 'فاتح', 'داكن', 'حسب الجهاز', 'رجوع']) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });
}
