import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// «رجوع للرئيسية» after a finished order has to land on the preview's own
/// first tab, in both preview routes: the standalone page and the iframe the
/// dashboard frames. It used to match only the first, so inside the iframe the
/// button emptied the stack and pushed the platform's home — the preview
/// "exited" onto the builder's own page.
void main() {
  Future<void> pumpPreview(
    WidgetTester tester,
    String shellRoute,
    GlobalKey<NavigatorState> key,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: key,
        initialRoute: shellRoute,
        onGenerateRoute: (settings) => MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => switch (settings.name) {
            '/checkout' => Builder(
              builder: (ctx) => TextButton(
                onPressed: () => ShellHome.backToHome(ctx, fallbackRoute: '/'),
                child: const Text('رجوع للرئيسية'),
              ),
            ),
            _ when settings.name == shellRoute => const Text('shell'),
            _ => const Text('platform home'),
          },
        ),
      ),
    );
    key.currentState!.pushNamed('/checkout');
    await tester.pumpAndSettle();
    expect(find.text('رجوع للرئيسية'), findsOneWidget);
  }

  for (final shell in const ['/preview/tpl-store', '/preview-embed/tpl-store']) {
    testWidgets('$shell keeps back-to-home inside the preview', (tester) async {
      final key = GlobalKey<NavigatorState>();
      final before = ShellHome.requests.value;
      await pumpPreview(tester, shell, key);

      await tester.tap(find.text('رجوع للرئيسية'));
      await tester.pumpAndSettle();

      // The shell is what is on screen: the order screen is gone and the
      // platform's own home was never pushed.
      expect(find.text('shell'), findsOneWidget);
      expect(find.text('رجوع للرئيسية'), findsNothing);
      expect(find.text('platform home'), findsNothing);
      // The shell heard the request, so it can select its first tab.
      expect(ShellHome.requests.value, before + 1);
    });
  }

  testWidgets('a generated app keeps back-to-home inside /home', (
    tester,
  ) async {
    final key = GlobalKey<NavigatorState>();
    await pumpPreview(tester, '/home', key);

    await tester.tap(find.text('رجوع للرئيسية'));
    await tester.pumpAndSettle();

    expect(find.text('shell'), findsOneWidget);
    expect(find.text('platform home'), findsNothing);
  });
}
