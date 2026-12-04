import '../../domain/entities/push_device.dart';

/// Wire format of the push-device endpoints
/// (`/api/v1/notifications/{userId}/devices`).
///
/// A registered device comes back as
/// `{"platform": "ANDROID", "tokenFingerprint": "273fb52d4ade",
///   "lastSeenAt": "..."}`; the list endpoint wraps those in
/// `{"devices": [...], "sender": "log"}`.
final class PushDeviceDto {
  const PushDeviceDto({
    required this.platform,
    required this.tokenFingerprint,
    required this.lastSeenAt,
  });

  factory PushDeviceDto.fromJson(Map<String, dynamic> json) {
    String require(String key) {
      final value = json[key];
      if (value is String && value.isNotEmpty) return value;
      throw FormatException('Malformed device: missing or empty `$key`.');
    }

    final lastSeenRaw = require('lastSeenAt');
    return PushDeviceDto(
      platform: require('platform'),
      tokenFingerprint: require('tokenFingerprint'),
      lastSeenAt:
          DateTime.tryParse(lastSeenRaw) ??
          (throw FormatException(
            'Malformed device: unparseable `lastSeenAt` `$lastSeenRaw`.',
          )),
    );
  }

  final String platform;
  final String tokenFingerprint;
  final DateTime lastSeenAt;

  Map<String, dynamic> toJson() => {
    'platform': platform,
    'tokenFingerprint': tokenFingerprint,
    'lastSeenAt': lastSeenAt.toUtc().toIso8601String(),
  };

  PushDevice toDomain() => PushDevice(
    platform: platform,
    tokenFingerprint: tokenFingerprint,
    lastSeenAt: lastSeenAt,
  );

  /// Parses the `{"devices": [...], "sender": "..."}` envelope.
  static PushDevices devicesFromEnvelope(Map<String, dynamic> json) {
    final items = json['devices'];
    if (items is! List) {
      throw const FormatException(
        'Malformed devices response: `devices` must be an array.',
      );
    }
    final sender = json['sender'];
    return PushDevices(
      devices: items
          .map(
            (item) => PushDeviceDto.fromJson(
              item as Map<String, dynamic>,
            ).toDomain(),
          )
          .toList(),
      sender: sender is String && sender.isNotEmpty ? sender : 'log',
    );
  }
}
