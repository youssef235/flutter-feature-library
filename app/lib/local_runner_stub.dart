Never _no() => throw UnsupportedError('local runner needs the browser');

Future<Map<String, dynamic>> getJson(String url) async => _no();

Future<Map<String, dynamic>> postJson(
  String url,
  Map<String, dynamic> body,
) async => _no();

Future<bool> openDownload(String url, String filename) async => false;
