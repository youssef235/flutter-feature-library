/// Saves [bytes] as a file the user can open. Only the web build can do
/// this; elsewhere it reports that nothing was saved.
Future<bool> saveFile(
  String filename,
  List<int> bytes,
  String mimeType,
) async => false;
