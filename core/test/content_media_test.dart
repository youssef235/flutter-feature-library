import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('the key table matches the backend GET /icon-keys list exactly', () {
    expect(contentIcons.keys.toList(), [
      'shoes',
      'clothes',
      'watch',
      'bag',
      'phone',
      'headphones',
      'laptop',
      'home',
      'beauty',
      'toys',
      'sports',
      'books',
      'food',
      'drink',
      'dessert',
      'health',
      'tag',
      'burger',
      'pizza',
      'shawarma',
      'snack',
      'icecream',
      'barber',
      'dental',
      'spa',
      'fitness',
    ]);
  });

  test('contentIcon maps known keys and falls back to neutral', () {
    expect(contentIcon('shoes'), Icons.snowshoeing);
    expect(contentIcon(null), neutralContentIcon);
    expect(contentIcon('unknown-key'), neutralContentIcon);
  });

  testWidgets('ContentImage without imageUrl shows the key icon', (t) async {
    await t.pumpWidget(
      const MaterialApp(
        home: ContentImage(iconKey: 'bag', color: Color(0xFF000000)),
      ),
    );
    expect(find.byIcon(Icons.shopping_bag_outlined), findsOneWidget);
  });

  testWidgets('ContentImage with nothing shows the neutral placeholder', (
    t,
  ) async {
    await t.pumpWidget(
      const MaterialApp(home: ContentImage(color: Color(0xFF000000))),
    );
    expect(find.byIcon(neutralContentIcon), findsOneWidget);
  });
}
