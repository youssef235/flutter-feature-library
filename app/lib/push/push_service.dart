import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'push_config.dart';

/// How a push registration ended. A host logs it, so a build with no config
/// says so instead of looking like push is on.
enum PushOutcome {
  registered,
  notConfigured,
  unsupported,
  denied,
  noToken,
  failed,
}

/// Runs after a notification wakes the app in the background. It must be a
/// top-level function: the platform starts a fresh isolate for it.
@pragma('vm:entry-point')
Future<void> pushBackgroundHandler(RemoteMessage message) async {
  if (Firebase.apps.isEmpty) return;
}

/// One push registration per running app: asks for the notification
/// permission, keeps the device token registered with the backend for the
/// signed-in user, follows token refreshes, unregisters at sign-out and shows
/// a message that arrives while the app is open.
final class PushService {
  PushService._();

  static final PushService instance = PushService._();

  /// Where a foreground message is shown. Attached to every MaterialApp the
  /// app builds, so a message that arrives mid-screen is visible.
  final GlobalKey<ScaffoldMessengerState> messengerKey =
      GlobalKey<ScaffoldMessengerState>();

  /// The Android host's notification shade. Firebase posts there itself only
  /// when the app is in the background, so the foreground case asks the host.
  static const MethodChannel _shade = MethodChannel('banna/notifications');

  PushDeviceRegistrar? _registrar;
  String? _userId;
  String? _token;
  StreamSubscription<String>? _refresh;
  StreamSubscription<RemoteMessage>? _messages;

  /// The last outcome, for a settings row or a log to read.
  PushOutcome? outcome;

  /// The backend client that stores device tokens, from the host. An app
  /// composed without notifications never calls this.
  void attach(PushDeviceRegistrar registrar) => _registrar = registrar;

  String get _platform =>
      defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android';

  Future<PushOutcome> start(String userId) async {
    final registrar = _registrar;
    if (registrar == null) return outcome = PushOutcome.notConfigured;
    // Values from --dart-define win; with none, the build's own
    // google-services.json is the config.
    final config = PushConfig.fromEnvironment();
    // Web push needs its own service worker and VAPID key; until that ships,
    // the browser build reports itself unsupported rather than failing.
    if (kIsWeb) return outcome = PushOutcome.unsupported;
    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp(
          options: config.isConfigured ? config.options : null,
        );
      }
      FirebaseMessaging.onBackgroundMessage(pushBackgroundHandler);
      final messaging = FirebaseMessaging.instance;
      // iOS draws the banner itself for a message that arrives while the app
      // is open, once it is told to. Android has no such switch: the host
      // posts it (see _showForeground).
      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.iOS) {
        await messaging.setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
      }
      final settings = await messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        return outcome = PushOutcome.denied;
      }
      // The backend stores an FCM token; 17.x points at the newer FID
      // registration, which the backend does not send to yet.
      // ignore: deprecated_member_use
      final token = await messaging.getToken();
      if (token == null || token.isEmpty) return outcome = PushOutcome.noToken;
      _userId = userId;
      _token = token;
      await registrar.registerDevice(userId, token: token, platform: _platform);
      // ignore: deprecated_member_use
      _refresh ??= messaging.onTokenRefresh.listen(_onTokenRefresh);
      _messages ??= FirebaseMessaging.onMessage.listen(_showForeground);
      return outcome = PushOutcome.registered;
    } catch (_) {
      return outcome = PushOutcome.failed;
    }
  }

  /// A rotated token replaces the old one: the backend must forget a token
  /// it can no longer deliver to.
  Future<void> _onTokenRefresh(String token) async {
    final userId = _userId;
    final registrar = _registrar;
    if (userId == null || registrar == null) return;
    final previous = _token;
    _token = token;
    try {
      await registrar.registerDevice(userId, token: token, platform: _platform);
      if (previous != null && previous != token) {
        await registrar.removeDevice(
          userId,
          token: previous,
          platform: _platform,
        );
      }
    } catch (_) {
      // A refresh that fails keeps the old token registered; the next
      // refresh tries again.
    }
  }

  Future<void> _showForeground(RemoteMessage message) async {
    final title = message.notification?.title ?? message.data['title'] ?? '';
    final body = message.notification?.body ?? message.data['body'] ?? '';
    if (title.isEmpty && body.isEmpty) return;
    // The shade first: a message that arrives while the app is open has to look
    // like the one that arrives while it is closed, and tapping it opens the
    // app. A host that cannot post (a test, a platform without the channel)
    // falls back to the in-app banner so the message is not lost.
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      try {
        final shown = await _shade.invokeMethod<bool>('show', {
          'title': title,
          'body': body,
        });
        if (shown ?? false) return;
      } catch (_) {
        // No host handler on this build: use the banner below.
      }
    }
    final text = title.isEmpty
        ? body
        : body.isEmpty
        ? title
        : '$title\n$body';
    messengerKey.currentState?.showSnackBar(SnackBar(content: Text(text)));
  }

  /// Sign-out: the device must stop receiving this user's notifications.
  Future<void> stop() async {
    final userId = _userId;
    final token = _token;
    final registrar = _registrar;
    await _refresh?.cancel();
    await _messages?.cancel();
    _refresh = null;
    _messages = null;
    _userId = null;
    _token = null;
    if (userId == null || token == null || registrar == null) return;
    try {
      await registrar.removeDevice(userId, token: token, platform: _platform);
    } catch (_) {
      // A device left registered is cleaned up on the next sign-in.
    }
  }
}
