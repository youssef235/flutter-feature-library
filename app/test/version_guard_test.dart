import 'package:banna_app/version_guard.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Widget _app({
  required String current,
  required Future<String?> Function() fetch,
  required void Function() reload,
}) => MaterialApp(
  home: VersionGuard(
    current: current,
    fetchDeployed: fetch,
    reload: reload,
    every: const Duration(seconds: 1),
    child: const Scaffold(body: Text('page')),
  ),
);

void main() {
  testWidgets('a newer deployed version shows the banner and reload works', (
    t,
  ) async {
    var reloaded = 0;
    await t.pumpWidget(
      _app(
        current: 'aaaaaaa',
        fetch: () async => 'bbbbbbb',
        reload: () => reloaded++,
      ),
    );
    expect(find.byKey(const Key('stale_version_banner')), findsNothing);
    await t.pump(const Duration(seconds: 16));
    expect(find.text('في نسخة جديدة، حدّث الصفحة'), findsOneWidget);
    await t.tap(find.byKey(const Key('stale_version_reload')));
    expect(reloaded, 1);
    await t.pumpWidget(const SizedBox());
  });

  testWidgets('same version, unreadable version or empty bundle stay quiet', (
    t,
  ) async {
    for (final (cur, dep) in [
      ('aaaaaaa', 'aaaaaaa'),
      ('aaaaaaa', null),
      ('', 'bbbbbbb'),
    ]) {
      await t.pumpWidget(
        _app(current: cur, fetch: () async => dep, reload: () {}),
      );
      await t.pump(const Duration(seconds: 20));
      expect(find.byKey(const Key('stale_version_banner')), findsNothing);
      await t.pumpWidget(const SizedBox());
    }
  });
}
