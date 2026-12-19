import 'package:feature_auth/feature_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// A browser draws no emoji flag, so the list shows the country's ISO code in
/// a small badge instead of an empty slot.
void main() {
  testWidgets('the web badge shows the country code, not a flag emoji', (
    tester,
  ) async {
    final egypt = dialCodeEntry('+20');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: DialFlagBadge(entry: egypt)),
      ),
    );
    expect(find.byKey(const Key('auth.dialFlagBadge')), findsOneWidget);
    expect(find.text('EG'), findsOneWidget);
    expect(find.text(egypt.flag), findsNothing);
  });

  test('the emoji is still what a phone gets', () {
    // The badge is the browser's fallback; the emoji path stays for phones.
    expect(dialCodeEntry('+20').flag.isNotEmpty, isTrue);
    expect(dialCodeEntry('+966').iso, 'SA');
  });
}
