/// Hands a download URL to the browser. Only the web build can do this;
/// elsewhere it reports that nothing was started.
Future<bool> openDownload(String url, String filename) async => false;
