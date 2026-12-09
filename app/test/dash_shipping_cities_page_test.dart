import 'package:banna_app/apps_store.dart';
import 'package:banna_app/owner_admin_api.dart';
import 'package:banna_app/ui/dash/shell.dart';
import 'package:banna_app/ui/dash/store_shipping_cities_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_owner_admin_api.dart';
import 'support/memory_apps_api.dart';

AppProject _app() => AppProject(
  id: 'app-1234',
  name: 'متجر ورد',
  templateId: 'store',
  components: const ['store_catalog'],
  createdAt: 0,
);

ShippingCity _city(String id, String name, num price, int position) =>
    ShippingCity(id: id, name: name, price: price, position: position);

Future<void> _pump(WidgetTester tester, FakeOwnerAdminApi api) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: DashStoreShippingCitiesPage(
            t: Dash.of(context),
            app: _app(),
            store: AppsStore.memory(api: MemoryAppsApi()),
            api: api,
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('no city yet says delivery will not run and pickup still does', (
    tester,
  ) async {
    final api = FakeOwnerAdminApi();
    await _pump(tester, api);

    expect(api.calls, contains('shippingCities'));
    expect(find.text('مفيش مدن توصيل لسه.'), findsOneWidget);
    expect(
      find.text(
        'التوصيل مش هيشتغل غير لما تضيف مدينة واحدة على الأقل. '
        'الاستلام من الفرع شغال من غير مدن.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('a city is added with its price and the list comes back', (
    tester,
  ) async {
    final api = FakeOwnerAdminApi();
    await _pump(tester, api);

    await tester.enterText(find.byType(TextField).first, 'الجيزة');
    await tester.enterText(find.byType(TextField).at(1), '30');
    await tester.pumpAndSettle();
    await tester.tap(find.text('أضف المدينة'));
    await tester.pumpAndSettle();

    expect(api.calls, contains('createCity:الجيزة:30'));
    expect(find.text('الجيزة'), findsWidgets);
    expect(find.text('٣٠.٠٠ ج'), findsOneWidget);
  });

  testWidgets('the add button stays shut while the name is empty', (
    tester,
  ) async {
    final api = FakeOwnerAdminApi();
    await _pump(tester, api);

    await tester.enterText(find.byType(TextField).at(1), '30');
    await tester.pumpAndSettle();
    await tester.tap(find.text('أضف المدينة'));
    await tester.pumpAndSettle();

    expect(
      api.calls.where((c) => c.startsWith('createCity')),
      isEmpty,
    );
  });

  testWidgets('a price that is not a number keeps the button shut', (
    tester,
  ) async {
    final api = FakeOwnerAdminApi();
    await _pump(tester, api);

    await tester.enterText(find.byType(TextField).first, 'الجيزة');
    await tester.enterText(find.byType(TextField).at(1), 'ببلاش');
    await tester.pumpAndSettle();
    await tester.tap(find.text('أضف المدينة'));
    await tester.pumpAndSettle();

    expect(api.calls.where((c) => c.startsWith('createCity')), isEmpty);
    expect(find.text('السعر لازم يكون رقم صفر أو أكبر.'), findsOneWidget);
  });

  testWidgets('deleting a city asks first, then calls the server', (
    tester,
  ) async {
    final api = FakeOwnerAdminApi()
      ..citiesList = [_city('cty-1', 'الجيزة', 30, 0)];
    await _pump(tester, api);

    await tester.tap(find.byKey(const Key('shipping.delete.cty-1')));
    await tester.pumpAndSettle();
    expect(find.textContaining('حذف مدينة «الجيزة»'), findsOneWidget);

    await tester.tap(find.text('احذف المدينة'));
    await tester.pumpAndSettle();

    expect(api.calls, contains('deleteCity:cty-1'));
    expect(find.text('مفيش مدن توصيل لسه.'), findsOneWidget);
  });

  testWidgets('editing a price sends only the field that changed', (
    tester,
  ) async {
    final api = FakeOwnerAdminApi()
      ..citiesList = [_city('cty-1', 'الجيزة', 30, 0)];
    await _pump(tester, api);

    await tester.tap(find.byKey(const Key('shipping.edit.cty-1')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find
          .descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextField),
          )
          .at(1),
      '90',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('احفظ'));
    await tester.pumpAndSettle();

    expect(api.calls, contains('updateCity:cty-1:-:90'));
    expect(api.citiesList.single.price, 90);
    expect(find.text('٩٠.٠٠ ج'), findsOneWidget);
  });
}
