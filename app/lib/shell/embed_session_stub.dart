/// The session a page hands its preview.
typedef EmbedSession = ({String token, String? userId, String? appId});

/// Not a browser: there is no page to ask, so there is no session.
Future<EmbedSession?> awaitEmbedSession({
  Duration timeout = const Duration(seconds: 20),
}) async => null;

/// Not a browser: there is no page around this preview.
bool embedIsFramed() => false;

/// Not a browser: there is no stored session on this origin.
String? ownerTokenHere() => null;
