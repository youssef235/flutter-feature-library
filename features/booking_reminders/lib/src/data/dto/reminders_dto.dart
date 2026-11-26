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
                );
              })
              .toList(growable: false),
        ),
      );

  static Map<String, dynamic> requestJson(
          {required bool dayBefore,
          required bool twoHours,
          required bool travelAlert}) =>
      {
        'dayBefore': dayBefore,
        'twoHours': twoHours,
        'travelAlert': travelAlert,
      };
}
