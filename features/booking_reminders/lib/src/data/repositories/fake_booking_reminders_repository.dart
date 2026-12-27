import 'dart:convert';

import 'package:app_core/app_core.dart';

import '../../domain/entities/reminders.dart';
import '../../domain/repositories/booking_reminders_repository.dart';

/// Offline reminders with the backend defaults (all switches on).
///
/// The switches are kept in the host's own store, so a preview that reloads
/// the page shows what the customer left behind, exactly as the backend
/// would answer after a reload.
final class FakeBookingRemindersRepository
    implements BookingRemindersRepository {
  FakeBookingRemindersRepository({KeyValueStore? storage}) : _storage = storage;

  static const _delay = Duration(milliseconds: 50);
  static const _key = 'booking_reminders.settings.v1';

  final KeyValueStore? _storage;

  bool _dayBefore = true;
  bool _twoHours = true;
  bool _travel = true;

  void _readStored() {
    final raw = _storage?.read(_key);
    if (raw == null || raw.isEmpty) return;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      _dayBefore = (json['dayBefore'] as bool?) ?? _dayBefore;
      _twoHours = (json['twoHours'] as bool?) ?? _twoHours;
      _travel = (json['travelAlert'] as bool?) ?? _travel;
    } catch (_) {
      // A store that no longer parses is not worth failing the screen over.
    }
  }

  Future<void> _writeStored() async {
    await _storage?.write(
      _key,
      jsonEncode({
        'dayBefore': _dayBefore,
        'twoHours': _twoHours,
        'travelAlert': _travel,
      }),
    );
  }

  RemindersView _view() => RemindersView(
    enabledCount:
        (_dayBefore ? 1 : 0) + (_twoHours ? 1 : 0) + (_travel ? 1 : 0),
    options: [
      ReminderOption(
        key: 'dayBefore',
        title: 'تذكير قبل الموعد بيوم',
        // The truth today: a reminder is an in-app notification. WhatsApp is
        // not wired to reminders at all, so the screen must not promise it.
        channel: 'إشعار داخل التطبيق',
        description: 'بيوصلك قبل الموعد بـ ٢٤ ساعة.',
        enabled: _dayBefore,
      ),
      ReminderOption(
        key: 'twoHours',
        title: 'تذكير قبل الموعد بساعتين',
        channel: 'إشعار داخل التطبيق',
        description: 'لديك وقت لتستعد وتتحرك.',
        enabled: _twoHours,
      ),
      ReminderOption(
        key: 'travelAlert',
        title: 'تنبيه وقت التحرك',
        // No traffic is read and no departure time is computed: the alert is the
        // same in-app notification as the other two.
        channel: 'إشعار داخل التطبيق',
        description: 'بنفكرك تراجع وقت التحرك قبل الموعد.',
        enabled: _travel,
      ),
    ],
  );

  @override
  Future<RemindersView> load(String userId) async {
    await Future<void>.delayed(_delay);
    _readStored();
    return _view();
  }

  @override
  Future<RemindersView> update(
    String userId, {
    required bool dayBefore,
    required bool twoHours,
    required bool travelAlert,
  }) async {
    await Future<void>.delayed(_delay);
    _dayBefore = dayBefore;
    _twoHours = twoHours;
    _travel = travelAlert;
    await _writeStored();
    return _view();
  }
}
