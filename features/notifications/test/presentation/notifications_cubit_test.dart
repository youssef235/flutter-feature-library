import 'package:app_core/app_core.dart';
import 'package:feature_notifications/feature_notifications.dart';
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

  test('load fills the inbox and emits the unread count', () async {
    final emitted = expectLater(
      bus.on<UnreadNotificationsChanged>(),
      emits(isA<UnreadNotificationsChanged>()),
    );

    await cubit.load('u-1');
    await emitted;

    expect(cubit.state.status, NotificationsStatus.ready);
    expect(cubit.state.items, isNotEmpty);
    expect(cubit.state.unreadCount, greaterThan(0));
  });

  test('markAllRead clears the unread count and emits zero', () async {
    await cubit.load('u-1');
    final emitted = expectLater(
      bus.on<UnreadNotificationsChanged>(),
      emits(predicate<UnreadNotificationsChanged>((e) => e.count == 0)),
    );

    await cubit.markAllRead();
    await emitted;

    expect(cubit.state.unreadCount, 0);
    expect(cubit.state.items.every((item) => item.isRead), isTrue);
  });

  test('markAllRead before any load is a no-op, not a crash', () async {
    await cubit.markAllRead();

    expect(cubit.state.status, NotificationsStatus.initial);
  });

  test('markAllRead with an all-read inbox skips the repository', () async {
    await cubit.load('u-1');
    await cubit.markAllRead();
    final snapshot = cubit.state;

    await cubit.markAllRead();

    expect(identical(cubit.state, snapshot), isTrue);
  });
}
