/// Where a push token is stored for the signed-in user.
///
/// The notifications feature's repository implements this contract and the
/// host hands an instance to the push service. An app composed without the
/// notifications feature never attaches one: the service reports
/// `notConfigured` instead of referencing a feature type, so that app still
/// compiles.
abstract interface class PushDeviceRegistrar {
  /// Registers a push token (`android`/`ios`) for the user.
  Future<void> registerDevice(
    String userId, {
    required String token,
    required String platform,
  });

  /// Removes a token at sign-out.
  Future<void> removeDevice(
    String userId, {
    required String token,
    required String platform,
  });
}
