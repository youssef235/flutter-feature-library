/// The coupons page writes: a coupon is created with the app's own kind, an
/// edit sends only what changed, and a delete that the server did not take
/// does not read as «اتشال».
library;

import 'package:banna_app/apps_store.dart';
import 'package:banna_app/owner_admin_api.dart';
import 'package:banna_app/ui/dash/owner_pages.dart';
import 'package:banna_app/ui/dash/shell.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_owner_admin_api.dart';
import 'support/memory_apps_api.dart';

AppProject _app({List<String> components = const ['store_catalog']}) =>
    AppProject(
      id: 'app-1234',
      name: 'متجر ورد',
      templateId: 'store',
      components: components,
      createdAt: 0,
    );

OwnerCoupon _coupon(String code, String title) => OwnerCoupon(
  code: code,
  kind: 'store',
  title: title,
  terms: '',
  validUntil: '2027-01-31',
  validityLabel: 'صالح حتى ٣١ يناير',
  percentOff: 10,
  maxDiscount: 50,
  position: 0,
  uses: 3,
);

Future<void> _pump(
  WidgetTester tester,
  FakeOwnerAdminApi api, {
  AppProject? app,
}) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Builder(
        builder: (context) => Scaffold(
          body: DashOwnerCouponsPage(
            t: Dash.of(context),
            app: app ?? _app(),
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
  testWidgets('an empty list says there are no coupons yet', (tester) async {
    final api = FakeOwnerAdminApi();
    await _pump(tester, api);
    expect(api.calls, contains('coupons'));
    expect(find.text('لا توجد كوبونات على هذا التطبيق حتى الآن.'), findsOneWidget);
  });

  testWidgets('a store coupon is created with kind store', (tester) async {
    final api = FakeOwnerAdminApi();
    await _pump(tester, api);

    await tester.enterText(find.byKey(const Key('coupon.code')), 'SAVE20');
    await tester.enterText(
      find.byKey(const Key('coupon.title')),
      'خصم ٢٠٪ على الأوردر',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('coupon.create')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('createCoupon:SAVE20:store'));
    expect(find.text('الكوبون «SAVE20» اتضاف.'), findsOneWidget);
    expect(api.couponsList.map((c) => c.code), contains('SAVE20'));
  });

  testWidgets('a restaurant app creates kind food', (tester) async {
    final api = FakeOwnerAdminApi();
    await _pump(
      tester,
      api,
      app: _app(components: const ['catalog']),
    );

    await tester.enterText(find.byKey(const Key('coupon.code')), 'FOOD5');
    await tester.enterText(find.byKey(const Key('coupon.title')), 'خصم ٥٪');
    await tester.pump();
    await tester.tap(find.byKey(const Key('coupon.create')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('createCoupon:FOOD5:food'));
  });

  testWidgets('a bad code keeps the create button off', (tester) async {
    final api = FakeOwnerAdminApi();
    await _pump(tester, api);

    await tester.enterText(find.byKey(const Key('coupon.code')), 'a b');
    await tester.enterText(find.byKey(const Key('coupon.title')), 'خصم');
    await tester.pump();

    expect(find.text('الكود من ٢ لـ٢٤ حرف أو رقم أو - أو _.'), findsOneWidget);
    await tester.tap(
      find.byKey(const Key('coupon.create')),
      warnIfMissed: false,
    );
    await tester.pumpAndSettle();
    expect(api.calls.where((c) => c.startsWith('createCoupon')), isEmpty);
  });

  testWidgets('an edit sends only the changed fields', (tester) async {
    final api = FakeOwnerAdminApi()..couponsList = [_coupon('SAVE10', 'قديم')];
    await _pump(tester, api);

    await tester.tap(find.byKey(const Key('coupon.edit.SAVE10')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('coupon.edit.title')),
      'جديد',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('coupon.edit.save')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('updateCoupon:SAVE10'));
    expect(api.couponsList.first.title, 'جديد');
  });

  testWidgets('a delete the server took says the coupon is gone', (
    tester,
  ) async {
    final api = FakeOwnerAdminApi()..couponsList = [_coupon('SAVE10', 'عرض')];
    await _pump(tester, api);

    await tester.tap(find.byKey(const Key('coupon.delete.SAVE10')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('احذف الكوبون'));
    await tester.pumpAndSettle();

    expect(api.calls, contains('deleteCoupon:SAVE10'));
    expect(find.text('حُذف الكوبون «SAVE10».'), findsOneWidget);
    expect(api.couponsList, isEmpty);
  });

  testWidgets('a delete the server ignored says the coupon is still there', (
    tester,
  ) async {
    final api = _StubbornApi()..couponsList = [_coupon('SAVE10', 'عرض')];
    await _pump(tester, api);

    await tester.tap(find.byKey(const Key('coupon.delete.SAVE10')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('احذف الكوبون'));
    await tester.pumpAndSettle();

    expect(find.text('الكوبون «SAVE10» ما زال موجودًا، ولم يُحذف.'), findsOneWidget);
  });
}

/// Answers 204 to the delete and keeps the coupon anyway: the page must not
/// repeat the server's word without checking the list it sent back.
class _StubbornApi extends FakeOwnerAdminApi {
  @override
  Future<void> deleteCoupon(String appId, String code) async {
    calls.add('deleteCoupon:$code');
  }
}
