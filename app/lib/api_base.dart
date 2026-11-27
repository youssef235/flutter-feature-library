/// The client base URL, always `https://host/api/v1/`, whatever shape the
/// build was given: `https://host`, `https://host/`, `https://host/api/v1`
/// or `https://host/api/v1/`. The Android pipeline passes the value with
/// `/api/v1` and the web build without it; both must reach the same paths.
String apiBaseWithVersion(String raw) {
  var base = raw.trim();
  base = base.replaceAll(RegExp(r'/+$'), '');
  while (base.endsWith('/api/v1')) {
    base = base.substring(0, base.length - '/api/v1'.length);
    base = base.replaceAll(RegExp(r'/+$'), '');
  }
  return '$base/api/v1/';
}
