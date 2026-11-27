import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// The version the host serves right now (`/version.txt`, written next to the
/// bundle at build time). Null when it cannot be read or is not a version.
Future<String?> fetchDeployedVersion() async {
  try {
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final res = await web.window
        .fetch('version.txt?t=$stamp'.toJS, web.RequestInit(cache: 'no-store'))
        .toDart;
    if (!res.ok) return null;
    final text = (await res.text().toDart).toDart.trim();
    return RegExp(r'^[0-9a-f]{7,40}$').hasMatch(text) ? text : null;
  } catch (_) {
    return null;
  }
}

void reloadPage() => web.window.location.reload();
