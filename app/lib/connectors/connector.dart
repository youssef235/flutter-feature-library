/// A piece of host wiring (rule 11): it maps one feature's events onto
/// another feature's incoming contract so features never import each other.
///
/// A host mounts every connector whose [requires] are all present in the
/// composed feature list. Inside a connector every other partner stays
/// optional: a missing partner is ignored without a crash.
abstract interface class Connector {
  /// Stable name, for logs and tests.
  String get id;

  /// Feature ids that must be composed for this connector to be useful.
  /// Empty means always mount.
  Set<String> get requires;

  /// Registers the listeners. Call once at host startup.
  void mount();
}
