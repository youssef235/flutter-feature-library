import 'dart:async';
import 'dart:js_interop';

import 'package:web/web.dart' as web;

import '../preview_session.dart';
import 'embed_frame_web.dart' show notifyParent;
import 'embed_route.dart';

/// The session a page hands its preview.
typedef EmbedSession = ({String token, String? userId, String? appId});

/// Asks the page for the app's session and waits for it.
///
/// The page fetches that session from the server with the owner's token, and
/// on the slow apps that call has been seen taking around 20 seconds. A short
/// wait here turned a slow preview into "could not load", so the wait is long
/// enough for the server's own latency to arrive: a slow preview still opens.
///
/// The preview announces itself with `hello` and the page answers with the
/// customer token it got for this app. Nothing is read from the owner's saved
/// state here: the token arrives in the message and dies with the page.
Future<EmbedSession?> awaitEmbedSession({
  Duration timeout = const Duration(seconds: 60),
}) {
  final done = Completer<EmbedSession?>();
  final ownOrigin = web.window.location.origin;
  late final JSFunction listener;
  void finish(EmbedSession? session) {
    if (done.isCompleted) return;
    web.window.removeEventListener('message', listener);
    done.complete(session);
  }

  listener = ((web.MessageEvent e) {
    if (e.origin != ownOrigin) return;
    final data = e.data.dartify();
    final refused = EmbedMessage.sessionFailedReasonOf(data);
    if (refused != null) {
      web.window.removeEventListener('message', listener);
      if (done.isCompleted) return;
      done.completeError(PreviewSessionRefused(refused));
      return;
    }
    final got = EmbedMessage.sessionOf(data);
    if (got == null) return;
    finish((token: got.token, userId: got.userId, appId: got.appId));
  }).toJS;
  web.window.addEventListener('message', listener);
  notifyParent(EmbedMessage.hello);
  return done.future.timeout(
    timeout,
    onTimeout: () {
      web.window.removeEventListener('message', listener);
      return null;
    },
  );
}

/// Whether this preview runs inside a page that frames it. A preview opened
/// on its own (`window.parent == window`) has no page to hand it a session.
bool embedIsFramed() {
  final parent = web.window.parent;
  if (parent == null) return false;
  return parent != web.window;
}

/// The token of the platform sign-in this origin already holds. Only a
/// preview opened on its own uses it: inside a frame the page hands the
/// preview its own customer token instead, and this is never called.
String? ownerTokenHere() => EmbedRoute.tokenFromSessionJson(
  web.window.localStorage.getItem(EmbedRoute.sessionKey),
);
