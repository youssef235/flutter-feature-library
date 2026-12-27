import 'package:app_core/app_core.dart';
import 'package:banna_app/component_info.dart';
import 'package:banna_app/pages/wizard/component_picker.dart';
import 'package:banna_app/templates.g.dart';
import 'package:banna_app/ui/dash/shell.dart';
import 'package:banna_app/ui/pui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Stub extends FeatureModule {
  _Stub(this.id);
  @override
  final String id;
  @override
  String get title => id;
  @override
  Map<String, WidgetBuilder> get routes => const {};
  @override
  String get initialRoute => '/x';
  @override
  void init(FeatureContext context) {}
}

/// The features step is the one screen the wizard shows on the way forward and
/// on the way back. Its chips have to agree with the cards: the number the
/// chip prints is the number of rows that are on.
void main() {
  Future<void> pump(WidgetTester tester, Set<String> selected) async {
    tester.view.physicalSize = const Size(1440, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: Pui.theme(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: ComponentPicker(
              features: <FeatureModule>[
                for (final id in componentInfo.keys) _Stub(id),
              ],
              template: restaurantTemplate,
              selected: selected,
              onChanged: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  String chipLabel(WidgetTester tester, String prefix) => tester
      .widgetList<Text>(find.byType(Text))
      .map((t) => t.data ?? '')
      .firstWhere((s) => s.startsWith(prefix), orElse: () => '');

  /// «٤» inside a chip label, as the chip prints it (Arabic-Indic digits).
  int numberIn(String label) {
    final latin = label.split('').map((c) {
      final i = '٠١٢٣٤٥٦٧٨٩'.indexOf(c);
      return i < 0 ? c : '$i';
    }).join();
    return int.parse(latin.replaceAll(RegExp(r'[^0-9]'), ''));
  }

  testWidgets('a template start counts every row it turns on', (tester) async {
    final selected = <String>{
      for (final id in restaurantTemplate.components)
        if (componentInfo.containsKey(id)) id,
    };
    await pump(tester, selected);
    final allowed = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .firstWhere((s) => s.startsWith('الكل ('), orElse: () => '');
    expect(allowed, isNotEmpty);
    final all = numberIn(allowed);
    final chosen = numberIn(chipLabel(tester, 'المحدد ('));
    final rest = numberIn(chipLabel(tester, 'غير المحدد ('));
    expect(chosen, selected.length);
    expect(chosen + rest, all);
    // Every chosen row draws its tick, so the count and the cards agree.
    expect(find.byType(DashTick).evaluate().length, chosen);
  });

  testWidgets('an app start counts the four it has', (tester) async {
    final selected = <String>{'auth', 'catalog', 'cart', 'addresses'};
    await pump(tester, selected);
    final allowed = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .firstWhere((s) => s.startsWith('الكل ('), orElse: () => '');
    final all = numberIn(allowed);
    final chosen = numberIn(chipLabel(tester, 'المحدد ('));
    expect(chosen, 4);
    expect(numberIn(chipLabel(tester, 'غير المحدد (')), all - 4);
    expect(find.byType(DashTick).evaluate().length, 4);
  });

  testWidgets('the search narrows the same list the chips count', (
    tester,
  ) async {
    await pump(tester, <String>{'auth'});
    await tester.enterText(find.byKey(const Key('component-search')), 'السلة');
    await tester.pumpAndSettle();
    expect(find.text('لا يوجد مكوّن بهذا الاسم.'), findsNothing);
  });
}
