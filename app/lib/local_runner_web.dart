import 'dart:convert';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

Future<Map<String, dynamic>> _read(web.Response r) async {
  final text = (await r.text().toDart).toDart;
  final j = text.isEmpty ? <String, dynamic>{} : jsonDecode(text);
  return j is Map<String, dynamic> ? j : <String, dynamic>{};
}

Future<Map<String, dynamic>> getJson(String url) async =>
    _read(await web.window.fetch(url.toJS).toDart);

Future<Map<String, dynamic>> postJson(
  String url,
  Map<String, dynamic> body,
) async {
  final init = web.RequestInit(
    method: 'POST',
    headers: {'Content-Type': 'application/json'}.jsify() as web.HeadersInit,
    body: jsonEncode(body).toJS,
  );
  return _read(await web.window.fetch(url.toJS, init).toDart);
}

/// Navigation, not fetch: the browser saves the file with its own progress.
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
