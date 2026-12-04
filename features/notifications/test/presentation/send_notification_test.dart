// The owner-side send: POST /api/v1/notifications/{userId} creates one entry,
// and the dialog must store it in the inbox the user will open.
import 'package:app_core/app_core.dart';
import 'package:feature_notifications/feature_notifications.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late EventBus bus;
  late FakeNotificationsRepository repository;
  late NotificationsCubit cubit;

  setUp(() {
    bus = EventBus();
    repository = FakeNotificationsRepository(latency: Duration.zero);
    cubit = NotificationsCubit(repository: repository, eventBus: bus);
  });

  test('send puts the new entry at the top of the inbox', () async {
    await cubit.load('u-1');
    final before = cubit.state.items.length;

    final sent = await cubit.send(
      title: 'عرض جديد',
      body: 'خصم ٢٠٪ على الشنط النهاردة',
    );

    expect(sent, isNotNull);
    expect(cubit.state.items.length, before + 1);
    expect(cubit.state.items.first.title, 'عرض جديد');
    expect(cubit.state.items.first.isRead, isFalse);
  });

  test('send before any load is a no-op, not a crash', () async {
    expect(await cubit.send(title: 'x', body: 'y'), isNull);
  });

  testWidgets('the dialog sends the typed title and body', (tester) async {
    await cubit.load('u-1');
    bool? result;

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () async {
                  result = await showSendNotificationDialog(context);
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('send-notification.title')),
      'إشعار تجريبي',
    );
    await tester.enterText(
      find.byKey(const Key('send-notification.body')),
      'نص الإشعار',
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('send-notification.submit')));
    await tester.pumpAndSettle();

    expect(result, isTrue);
    expect(cubit.state.items.first.title, 'إشعار تجريبي');
    expect(cubit.state.items.first.body, 'نص الإشعار');
  });
}
