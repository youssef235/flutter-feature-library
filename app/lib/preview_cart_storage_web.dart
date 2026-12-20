import 'package:web/web.dart' as web;

/// The host's own store, the one the preview page already keeps its session
/// and its other preview state in.
String? readPreviewCart(String key) => web.window.localStorage.getItem(key);

void writePreviewCart(String key, String json) =>
    web.window.localStorage.setItem(key, json);
