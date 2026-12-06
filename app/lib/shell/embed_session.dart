/// The app session a page hands its preview, and the channel it arrives on.
/// The preview is an iframe of the same origin: it asks the page for the
/// session (`hello`) and the page answers with a customer token for the app,
/// never with the owner's own token.
library;

export 'embed_session_stub.dart'
    if (dart.library.js_interop) 'embed_session_web.dart';
