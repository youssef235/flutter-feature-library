import '../../domain/entities/reminders.dart';

/// camelCase mirror of the backend RemindersResponse.
final class RemindersDto {
  const RemindersDto({required this.view});

  final RemindersView view;

  factory RemindersDto.fromJson(Map<String, dynamic> json) => RemindersDto(
    view: RemindersView(
      enabledCount: (json['enabledCount'] as num).toInt(),
      options: (json['options'] as List<dynamic>)
          .map((e) {
            final m = e as Map<String, dynamic>;
            return ReminderOption(
              key: m['key'] as String,
              title: m['title'] as String,
              channel: m['channel'] as String,
              description: m['description'] as String,
              enabled: m['enabled'] as bool,
              available: _available(m),
            );
          })
          .toList(growable: false),
    ),
  );

  /// `available` is the server's word on whether the reminder is delivered.
  /// Until it sends the field, the two reminders this app ships as live in-app
  /// notifications stay available and everything else reads as not available:
  /// the safe direction is «مش متاح», never a switch that promises nothing.
  static bool _available(Map<String, dynamic> m) {
    final value = m['available'];
    if (value is bool) return value;
    const live = {'dayBefore', 'twoHours'};
    return live.contains(m['key']);
  }

  static Map<String, dynamic> requestJson({
    required bool dayBefore,
    required bool twoHours,
    required bool travelAlert,
  }) => {
    'dayBefore': dayBefore,
    'twoHours': twoHours,
    'travelAlert': travelAlert,
  };
}
