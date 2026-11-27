import 'package:app_core/app_core.dart';
import 'package:feature_my_bookings/feature_my_bookings.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late EventBus eventBus;
  late MyBookingsCubit cubit;

  setUp(() {
    eventBus = EventBus();
    cubit = MyBookingsCubit(
      repository: FakeMyBookingsRepository(),
      eventBus: eventBus,
    );
  });

  tearDown(() => eventBus.dispose());

  test('the tabs split the four design bookings', () async {
    await cubit.loadFor('u1');
    expect(cubit.state.visible, hasLength(2));
    cubit.selectTab(MyBookingsTab.past);
    expect(cubit.state.visible.single.statusLabel, 'اتعمل');
    cubit.selectTab(MyBookingsTab.canceled);
    expect(cubit.state.visible.single.statusLabel, 'اتلغى');
  });

  test('opening a booking emits the event and loads the detail', () async {
    final opened = expectLater(
      eventBus.on<MyBookingOpened>(),
      emits(isA<MyBookingOpened>()),
    );
    await cubit.openDetail('u1', 'bk-1024');
    await opened;
    expect(cubit.state.detail!.number, 'BK-1024');
  });

  test('cancel moves the booking to the canceled tab and emits', () async {
    await cubit.loadFor('u1');
    final canceled = expectLater(
      eventBus.on<MyBookingCanceled>(),
      emits(isA<MyBookingCanceled>()),
    );
    await cubit.cancel('u1', 'bk-1024');
    await canceled;
    expect(cubit.state.countOf(MyBookingsTab.upcoming), 1);
    expect(cubit.state.countOf(MyBookingsTab.canceled), 2);
  });

  test('canceling a past booking surfaces a failure', () async {
    await cubit.loadFor('u1');
    await cubit.cancel('u1', 'bk-0990');
    expect(cubit.state.errorMessage, isNotEmpty);
  });

  test('reschedule and rebook leave as events', () async {
    await cubit.loadFor('u1');
    final r = expectLater(
      eventBus.on<MyBookingRescheduleRequested>(),
      emits(isA<MyBookingRescheduleRequested>()),
    );
    cubit.requestReschedule('bk-1024');
    await r;
    final b = expectLater(
      eventBus.on<MyBookingRebookRequested>(),
      emits(isA<MyBookingRebookRequested>()),
    );
    cubit.requestRebook('bk-0990');
    await b;
  });

  test('loading emits the upcoming bookings for the host', () async {
    final loaded = expectLater(
      eventBus.on<MyBookingsLoaded>(),
      emits(
        isA<MyBookingsLoaded>().having((e) => e.upcoming.length, 'upcoming', 2),
      ),
    );
    await cubit.loadFor('u1');
    await loaded;
  });
}
