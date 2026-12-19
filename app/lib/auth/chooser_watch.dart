import 'chooser_watch_stub.dart'
    if (dart.library.js_interop) 'chooser_watch_web.dart'
    as impl;

/// True when a press on Google's own button has opened the account chooser,
/// false when the page has the focus back.
///
/// Google's button is a frame the page cannot draw on, and it reports nothing
/// until it has a token, so a press is only visible as the focus leaving the
/// page for that frame. A plain loss of focus - another window, the Windows
/// key - is not a press and stays quiet. Outside the browser there is no
/// chooser to watch and the stream stays quiet.
Stream<bool> chooserFocus() => impl.chooserFocus();
