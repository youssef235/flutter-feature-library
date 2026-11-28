import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:banna_app/shell/phone_frame.dart';

Widget _host(Size size, {required VoidCallback onClose}) => MediaQuery(
  data: MediaQueryData(size: size),
  child: MaterialApp(
    home: PhoneFrame(
      onClose: onClose,
      narrow: () => const Scaffold(body: Text('narrow preview')),
      wide: () => MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const Scaffold(body: Text('inner screen')),
                ),
              ),
              child: const Text('wide preview'),
            ),
          ),
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('a wide page shows the preview inside a phone frame', (t) async {
    t.view.physicalSize = const Size(1280, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    var closed = false;
    await t.pumpWidget(
      _host(const Size(1280, 900), onClose: () => closed = true),
    );
    expect(find.byKey(const Key('preview.phoneFrame')), findsOneWidget);
    expect(find.text('wide preview'), findsOneWidget);
    expect(find.text('narrow preview'), findsNothing);
    // Screens the preview opens stay inside the frame.
    await t.tap(find.text('wide preview'));
    await t.pumpAndSettle();
    expect(find.text('inner screen'), findsOneWidget);
    expect(find.byKey(const Key('preview.phoneFrame')), findsOneWidget);
    await t.tap(find.byKey(const Key('preview.close')));
    expect(closed, isTrue);
  });

  testWidgets('a phone-sized page has no frame', (t) async {
    t.view.physicalSize = const Size(390, 844);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(_host(const Size(390, 844), onClose: () {}));
    expect(find.byKey(const Key('preview.phoneFrame')), findsNothing);
    expect(find.text('narrow preview'), findsOneWidget);
  });
}
