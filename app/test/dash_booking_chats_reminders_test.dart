import 'package:banna_app/apps_store.dart';
import 'package:banna_app/booking_admin_api.dart';
import 'package:banna_app/owner_admin_api.dart';
import 'package:banna_app/store_admin_api.dart' show Paged;
import 'package:banna_app/ui/dash/booking_admin_pages.dart';
import 'package:banna_app/ui/dash/shell.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fake_owner_admin_api.dart';
import 'support/memory_apps_api.dart';

class _Fake implements BookingAdminApi {
  final List<String> calls = [];

  @override
  Future<List<BookingChatSummary>> chats(String appId) async => const [
    BookingChatSummary(
      userId: 'au_1',
      lastFrom: 'user',
      lastText: 'عندكم مكان لركن العربية؟',
      lastTime: '٥:٤٠ م',
      messages: 2,
    ),
  ];

  @override
  Future<List<BookingChatMessage>> chatThread(
    String appId,
    String userId,
  ) async => const [
    BookingChatMessage(
      id: 'm1',
      fromUser: true,
      text: 'عندكم مكان لركن العربية؟',
      timeLabel: '٥:٤٠ م',
    ),
  ];

  @override
  Future<BookingChatMessage> sendChatMessage(
    String appId,
    String userId, {
    required String text,
  }) async {
    calls.add('send:$userId:$text');
    return BookingChatMessage(
      id: 'm2',
      fromUser: false,
      text: text,
      timeLabel: '٥:٤٢ م',
    );
  }

  @override
  Future<List<BookingReminderPrefs>> reminders(String appId) async => const [
    BookingReminderPrefs(
      userId: 'au_1',
      dayBefore: false,
      twoHours: true,
      travelAlert: true,
    ),
  ];

  @override
  Future<BookingReminderPrefs> saveReminder(
    String appId,
    String userId, {
    bool? dayBefore,
    bool? twoHours,
    bool? travelAlert,
  }) async {
    calls.add('save:$userId:$dayBefore:$twoHours:$travelAlert');
    return BookingReminderPrefs(
      userId: userId,
      dayBefore: dayBefore ?? false,
      twoHours: twoHours ?? true,
      travelAlert: travelAlert ?? true,
    );
  }

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

AppProject _app() => AppProject(
  id: 'app-1',
  name: 'صالون سارة',
  templateId: 'bookings',
  components: const ['auth', 'booking_catalog', 'my_bookings'],
  createdAt: 0,
);

void main() {
  testWidgets('a chat opens and the reply is sent to the server', (
    tester,
  ) async {
    final api = _Fake();
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: SingleChildScrollView(
              child: DashBookingChatsPage(
                t: Dash.of(context),
                app: _app(),
                store: AppsStore.memory(api: MemoryAppsApi()),
                api: api,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // A customer the server names nowhere reads as a person, never as the
    // raw account id.
    expect(find.text('au_1'), findsNothing);
    expect(find.text('عميل'), findsOneWidget);
    await tester.tap(find.byKey(const Key('booking.chat.open.au_1')));
    await tester.pumpAndSettle();
    // The list row keeps its preview, and the thread shows the message too.
    expect(find.text('العميل'), findsOneWidget);
    expect(find.text('عندكم مكان لركن العربية؟'), findsNWidgets(2));

    await tester.enterText(
      find.byKey(const Key('booking.chat.reply')),
      'أهلاً، فيه جراج',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('booking.chat.send')));
    await tester.pumpAndSettle();

    expect(api.calls, contains('send:au_1:أهلاً، فيه جراج'));
  });

  testWidgets('a reminder switch writes only its own field', (tester) async {
    final api = _Fake();
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: SingleChildScrollView(
              child: DashBookingRemindersPage(
                t: Dash.of(context),
                app: _app(),
                store: AppsStore.memory(api: MemoryAppsApi()),
                api: api,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('قبل الموعد بيوم'), findsOneWidget);
    final switches = find.byType(Switch);
    await tester.tap(switches.first);
    await tester.pumpAndSettle();

    expect(api.calls, contains('save:au_1:true:null:null'));
  });

  testWidgets('the chat row shows the customer name, not the account id', (
    tester,
  ) async {
    final owner = FakeOwnerAdminApi()
      ..customersPage = const Paged(
        items: [
          OwnerCustomer(
            userId: 'au_1',
            displayName: 'سارة',
            email: '',
            phone: '01000000001',
          ),
        ],
        page: 0,
        size: 20,
        total: 1,
      );
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: SingleChildScrollView(
              child: DashBookingChatsPage(
                t: Dash.of(context),
                app: _app(),
                store: AppsStore.memory(api: MemoryAppsApi()),
                api: _Fake(),
                ownerApi: owner,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('سارة · 01000000001'), findsOneWidget);
    expect(find.text('au_1'), findsNothing);

    await tester.tap(find.byKey(const Key('booking.chat.open.au_1')));
    await tester.pumpAndSettle();
    expect(find.text('المحادثة مع سارة'), findsOneWidget);
  });

  testWidgets('the reminders row shows the customer name too', (tester) async {
    final owner = FakeOwnerAdminApi()
      ..customersPage = const Paged(
        items: [OwnerCustomer(userId: 'au_1', displayName: 'سارة', email: '')],
        page: 0,
        size: 20,
        total: 1,
      );
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: SingleChildScrollView(
              child: DashBookingRemindersPage(
                t: Dash.of(context),
                app: _app(),
                store: AppsStore.memory(api: MemoryAppsApi()),
                api: _Fake(),
                ownerApi: owner,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('سارة · —'), findsOneWidget);
    expect(find.text('au_1'), findsNothing);
  });

  testWidgets('without the accounts feature the page never asks for customers', (
    tester,
  ) async {
    // After the server starts refusing endpoints of features an app does not
    // have, a chat page must not call the customers endpoint of an app with no
    // accounts feature: the customer stays an id on screen.
    final owner = FakeOwnerAdminApi()
      ..customersPage = const Paged(
        items: [OwnerCustomer(userId: 'au_1', displayName: 'سارة', email: '')],
        page: 0,
        size: 20,
        total: 1,
      );
    final app = AppProject(
      id: 'app-9',
      name: 'حجوزات من غير حسابات',
      templateId: 'bookings',
      components: const ['booking_catalog', 'booking_chat'],
      createdAt: 0,
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: SingleChildScrollView(
              child: DashBookingChatsPage(
                t: Dash.of(context),
                app: app,
                store: AppsStore.memory(api: MemoryAppsApi()),
                api: _Fake(),
                ownerApi: owner,
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(owner.calls.where((c) => c.startsWith('customers')), isEmpty);
    // The bookings are the other place a name can come from, so the id still
    // never reaches the screen.
    expect(find.text('au_1'), findsNothing);
    expect(find.text('عميل'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
