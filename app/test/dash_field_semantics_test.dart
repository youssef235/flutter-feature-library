import 'package:banna_app/ui/dash/shell.dart';
import 'package:banna_app/ui/dash/store_pages.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('a dashboard field is named by its label, not left a bare '
      'textbox', (tester) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => StoreField(
              t: Dash.of(context),
              label: 'العنوان',
              controller: controller,
              required: true,
            ),
          ),
        ),
      ),
    );
    await tester.pump();

    final node = tester.getSemantics(find.byType(TextField));
    expect(node.label, contains('العنوان'));
    handle.dispose();
  });
}
