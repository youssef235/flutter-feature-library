/// Hands a download URL to the browser. Only the web build can do this;
/// elsewhere it reports that nothing was started.
Future<bool> openDownload(String url, String filename) async => false;

/// Only the web build can save a fetched file; elsewhere nothing is started.
Future<bool> saveBytes(List<int> bytes, String filename) async => false;
