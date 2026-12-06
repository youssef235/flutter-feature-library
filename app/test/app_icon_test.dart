import 'package:banna_app/ui/app_icon.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The app icon: the owner's image when there is one, otherwise a tile
/// generated from the first letter of the app's name.
void main() {
  test('the letter comes from the first character of the name', () {
    expect(AppIcon.letterOf('متجر الندى'), 'م');
    expect(AppIcon.letterOf('  sacdcas '), 'S');
    expect(AppIcon.letterOf(''), '؟');
  });

  testWidgets('without an uploaded icon the tile shows the letter', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(child: AppIcon(name: 'متجر الندى', size: 54)),
        ),
      ),
    );
    expect(find.text('م'), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });

  testWidgets('an uploaded icon is shown as an image', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: AppIcon(
              name: 'متجر الندى',
              iconUrl: 'https://example.invalid/icon.png',
              size: 54,
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.byType(Image), findsOneWidget);
  });
}
