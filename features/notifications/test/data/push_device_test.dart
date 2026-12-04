// Push devices: the backend never returns the token, only a fingerprint, so
// the DTO and the fake must both read the device endpoints' shapes exactly
// (docs/payments-notifications-api.ar.md, section 2).
import 'package:feature_notifications/feature_notifications.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a device envelope parses with its sender', () {
    final devices = PushDeviceDto.devicesFromEnvelope({
      'devices': [
        {
          'platform': 'ANDROID',
          'tokenFingerprint': '273fb52d4ade',
          'lastSeenAt': '2026-12-04T05:00:00Z',
        },
      ],
      'sender': 'log',
    });

    expect(devices.devices, hasLength(1));
    expect(devices.devices.single.platform, 'ANDROID');
    expect(devices.devices.single.tokenFingerprint, '273fb52d4ade');
    expect(devices.delivers, isFalse);
  });

  test('a single registered device parses on its own', () {
    final device = PushDeviceDto.fromJson({
      'platform': 'IOS',
      'tokenFingerprint': 'abc123def456',
      'lastSeenAt': '2026-12-04T05:00:00Z',
    }).toDomain();

    expect(device.platform, 'IOS');
    expect(device.tokenFingerprint, 'abc123def456');
  });

  test('a malformed device says which field is wrong', () {
    expect(
      () => PushDeviceDto.fromJson({
        'platform': 'ANDROID',
        'tokenFingerprint': '',
        'lastSeenAt': '2026-12-04T05:00:00Z',
      }),
      throwsFormatException,
    );
    expect(
      () => PushDeviceDto.devicesFromEnvelope({'sender': 'log'}),
      throwsFormatException,
    );
  });

  test('the fake registers, lists and removes a device by fingerprint', () async {
    final repo = FakeNotificationsRepository(latency: Duration.zero);
    const token = 'fcm-token-0123456789abcdef';

    expect((await repo.devices('u1')).devices, isEmpty);

    final device = await repo.registerDevice(
      'u1',
      token: token,
      platform: 'android',
    );
    expect(device.platform, 'ANDROID');
    expect(
      device.tokenFingerprint,
      FakeNotificationsRepository.fingerprintOf(token),
    );

    final afterRegister = await repo.devices('u1');
    expect(
      afterRegister.devices.single.tokenFingerprint,
      device.tokenFingerprint,
    );
    expect(afterRegister.delivers, isFalse);

    final afterRemove = await repo.removeDevice(
      'u1',
      token: token,
      platform: 'android',
    );
    expect(afterRemove.devices, isEmpty);
  });
}
