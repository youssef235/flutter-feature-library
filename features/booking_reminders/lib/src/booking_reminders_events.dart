import 'package:app_core/app_core.dart';

/// Emitted after the reminder switches were saved (design b9).
final class BookingRemindersChanged extends AppEvent {
  const BookingRemindersChanged({required this.enabledCount});

  final int enabledCount;
}
