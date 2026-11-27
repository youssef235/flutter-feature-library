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
