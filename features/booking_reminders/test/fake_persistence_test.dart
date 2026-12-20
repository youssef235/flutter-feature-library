/// The preview's switches have to survive a reload: a customer who turned a
/// reminder off and came back must still find it off.
library;

import 'package:app_core/app_core.dart';
import 'package:feature_booking_reminders/feature_booking_reminders.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the switches survive a new repository over the same store', () async {
    final storage = InMemoryKeyValueStore();
    final first = FakeBookingRemindersRepository(storage: storage);
    await first.load('u1');
    await first.update(
      'u1',
      dayBefore: false,
      twoHours: true,
      travelAlert: false,
    );

    // A reload builds a brand new feature and repository.
    final second = FakeBookingRemindersRepository(storage: storage);
    final view = await second.load('u1');
    expect(view.isEnabled('dayBefore'), isFalse);
    expect(view.isEnabled('twoHours'), isTrue);
    expect(view.isEnabled('travelAlert'), isFalse);
    expect(view.enabledCount, 1);
  });

  test('a store that no longer parses falls back to the defaults', () async {
    final storage = InMemoryKeyValueStore();
    await storage.write('booking_reminders.settings.v1', 'not json');
    final view = await FakeBookingRemindersRepository(
      storage: storage,
    ).load('u1');
    expect(view.enabledCount, 3);
  });
}
