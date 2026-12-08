import 'dart:convert';

import 'package:web/web.dart' as web;

/// Hands a signed download URL to the browser by navigation (never fetch:
/// the file host sends no CORS headers). The server names the file with
/// Content-Disposition, and the browser shows its own progress.
Future<bool> openDownload(String url, String filename) async {
  final a = web.HTMLAnchorElement()
    ..href = url
    ..download = filename
    ..rel = 'noopener'
    ..style.display = 'none';
  web.document.body!.append(a);
  a.click();
  a.remove();
  return true;
}

/// Saves bytes the app already fetched with its own token. The signing key
/// sits behind an authenticated GET, so it cannot be handed to the browser as
/// a plain link: the bytes go into a data URL and are clicked.
Future<bool> saveBytes(List<int> bytes, String filename) async {
  final a = web.HTMLAnchorElement()
    ..href = 'data:application/octet-stream;base64,${base64Encode(bytes)}'
    ..download = filename
    ..rel = 'noopener'
    ..style.display = 'none';
  web.document.body!.append(a);
  a.click();
  a.remove();
  return true;
}
