import 'chooser_watch_stub.dart'
    if (dart.library.js_interop) 'chooser_watch_web.dart'
    as impl;

/// True while the browser window has lost focus, which is what happens when
/// Google's account chooser opens over the page.
///
/// Google's own button is a frame the page cannot draw on, and it reports
/// nothing until it has a token, so this is the only signal that a press
/// turned into a chooser. Outside the browser there is no chooser to watch and
/// the stream stays quiet.
Stream<bool> chooserFocus() => impl.chooserFocus();
