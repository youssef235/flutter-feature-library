import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _app(String initial) => MaterialApp(
  initialRoute: initial,
  onGenerateRoute: (s) => MaterialPageRoute<void>(
    settings: s,
    builder: (context) => Scaffold(
      body: Column(
        children: [
          Text('page ${s.name}'),
          TextButton(
            onPressed: () => Navigator.of(context).pushNamed('/deep'),
            child: const Text('push'),
          ),
          TextButton(
            onPressed: () =>
                ShellHome.backToHome(context, fallbackRoute: '/start'),
            child: const Text('home'),
          ),
        ],
      ),
    ),
  ),
);

void main() {
  testWidgets('goes back to the preview shell, not out of the preview', (
    t,
  ) async {
    await t.pumpWidget(_app('/preview/store'));
    await t.tap(find.text('push'));
    await t.pumpAndSettle();
    await t.tap(find.text('push'));
    await t.pumpAndSettle();
    final before = ShellHome.requests.value;
    await t.tap(find.text('home'));
    await t.pumpAndSettle();
    expect(find.text('page /preview/store'), findsOneWidget);
    expect(ShellHome.requests.value, before + 1);
  });

  testWidgets('the generated app home is a shell too', (t) async {
    await t.pumpWidget(_app('/home'));
    await t.tap(find.text('push'));
    await t.pumpAndSettle();
    await t.tap(find.text('home'));
    await t.pumpAndSettle();
    expect(find.text('page /home'), findsOneWidget);
  });

  testWidgets('without a shell the fallback route opens, as before', (t) async {
    await t.pumpWidget(_app('/other'));
    await t.tap(find.text('push'));
    await t.pumpAndSettle();
    final before = ShellHome.requests.value;
    await t.tap(find.text('home'));
    await t.pumpAndSettle();
    expect(find.text('page /start'), findsOneWidget);
    expect(ShellHome.requests.value, before);
  });
}
