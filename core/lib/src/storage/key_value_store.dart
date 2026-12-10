/// Simple key/value persistence contract shared by features.
///
/// The host app picks the implementation (in-memory for previews and tests,
/// SharedPreferences / secure storage adapters later) and hands it to each
/// feature through `FeatureContext`.
abstract interface class KeyValueStore {
  String? read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}

/// Volatile in-memory store. For tests, and for a host that has no
/// device preferences to hand.
final class InMemoryKeyValueStore implements KeyValueStore {
  final Map<String, String> _values = <String, String>{};

  @override
  String? read(String key) => _values[key];

  @override
  Future<void> write(String key, String value) async => _values[key] = value;

  @override
  Future<void> delete(String key) async => _values.remove(key);
}
