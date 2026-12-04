/// One device registered to receive push notifications for the user.
///
/// The backend never returns the push token itself, only a short
/// fingerprint of its hash, so a screen can name a device without holding
/// the credential (contract: `POST/GET /api/v1/notifications/{userId}/devices`).
final class PushDevice {
  const PushDevice({
    required this.platform,
    required this.tokenFingerprint,
    required this.lastSeenAt,
  });

  /// `ANDROID` or `IOS`, as the backend normalises it.
  final String platform;

  /// Twelve characters of the token's hash.
  final String tokenFingerprint;

  final DateTime lastSeenAt;

  @override
  bool operator ==(Object other) =>
      other is PushDevice &&
      other.platform == platform &&
      other.tokenFingerprint == tokenFingerprint &&
      other.lastSeenAt == lastSeenAt;

  @override
  int get hashCode => Object.hash(platform, tokenFingerprint, lastSeenAt);
}

/// The devices endpoint's answer: who is registered, and who sends.
final class PushDevices {
  const PushDevices({required this.devices, required this.sender});

  const PushDevices.none() : devices = const [], sender = 'log';

  final List<PushDevice> devices;

  /// `log` means the backend only logs (no real delivery yet); `fcm` means
  /// notifications are actually being sent.
  final String sender;

  bool get delivers => sender != 'log';
}
