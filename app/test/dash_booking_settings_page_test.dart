import 'package:banna_app/apps_store.dart';
import 'package:banna_app/booking_admin_api.dart';
import 'package:banna_app/ui/dash/booking_admin_pages.dart';
import 'package:banna_app/ui/dash/shell.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/memory_apps_api.dart';

class _Fake implements BookingAdminApi {
  _Fake({this.depositEnabled = true, this.depositPercent = 25});

  bool depositEnabled;
  int depositPercent;
  final List<String> calls = [];

  @override
  Future<BookingSettingsView> settings(String appId) async {
    calls.add('get');
    return BookingSettingsView(
      depositEnabled: depositEnabled,
      depositPercent: depositPercent,
    );
  }

  @override
  Future<BookingSettingsView> saveSettings(
    String appId, {
    bool? depositEnabled,
    int? depositPercent,
  }) async {
    calls.add('put:${depositEnabled ?? '-'}:${depositPercent ?? '-'}');
    this.depositEnabled = depositEnabled ?? this.depositEnabled;
    this.depositPercent = depositPercent ?? this.depositPercent;
    return BookingSettingsView(
      depositEnabled: this.depositEnabled,
      depositPercent: this.depositPercent,
    );
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

AppProject _app() => AppProject(
  id: 'app-1',
  name: 'صالون سارة',
  templateId: 'bookings',
  components: const ['booking_catalog', 'my_bookings'],
  createdAt: 0,
);

Widget _page(_Fake api) => MaterialApp(
  home: Builder(
    builder: (context) => Scaffold(
      body: SingleChildScrollView(
        child: DashBookingSettingsPage(
          t: Dash.of(context),
          app: _app(),
          store: AppsStore.memory(api: MemoryAppsApi()),
          api: api,
        ),
      ),
    ),
  ),
);

void main() {
  testWidgets('the page shows the server deposit and saves the switch off', (
    tester,
  ) async {
    final api = _Fake(depositPercent: 30);
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    expect(find.text('اطلب عربون'), findsOneWidget);
    expect(find.text('30'), findsOneWidget);

    await tester.tap(find.byKey(const Key('booking.settings.deposit')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('booking.settings.save')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('put:false:30'));
    expect(find.text('تم الحفظ'), findsOneWidget);
  });

  testWidgets('a percent outside 0..100 never reaches the server', (
    tester,
  ) async {
    final api = _Fake();
    await tester.pumpWidget(_page(api));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('booking.settings.percent')),
      '140',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('booking.settings.save')));
    await tester.pumpAndSettle();

    expect(api.calls, isNot(contains(startsWith('put:'))));
    expect(find.text('النسبة لازم تكون رقم من ٠ لـ ١٠٠.'), findsOneWidget);
  });
}
