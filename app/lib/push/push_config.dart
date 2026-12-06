import 'package:firebase_core/firebase_core.dart';

/// The Firebase client config a build carries.
///
/// The repo holds no `google-services.json` and no `firebase_options.dart`:
/// the values come from the build command (`--dart-define`) so one source
/// tree serves every app without committing a project's keys. A build with no
/// values reports itself unconfigured instead of pretending push works.
final class PushConfig {
  const PushConfig({
    required this.projectId,
    required this.appId,
    required this.apiKey,
    required this.messagingSenderId,
    this.storageBucket = '',
  });

  factory PushConfig.fromEnvironment() => const PushConfig(
    projectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
    appId: String.fromEnvironment('FIREBASE_APP_ID'),
    apiKey: String.fromEnvironment('FIREBASE_API_KEY'),
    messagingSenderId: String.fromEnvironment('FIREBASE_MESSAGING_SENDER_ID'),
    storageBucket: String.fromEnvironment('FIREBASE_STORAGE_BUCKET'),
  );

  final String projectId;
  final String appId;
  final String apiKey;
  final String messagingSenderId;
  final String storageBucket;

  /// True only when every value Firebase needs to start is present.
  bool get isConfigured =>
      projectId.isNotEmpty &&
      appId.isNotEmpty &&
      apiKey.isNotEmpty &&
      messagingSenderId.isNotEmpty;

  /// The defines a build is still missing, by their exact names.
  List<String> get missing => [
    if (projectId.isEmpty) 'FIREBASE_PROJECT_ID',
    if (appId.isEmpty) 'FIREBASE_APP_ID',
    if (apiKey.isEmpty) 'FIREBASE_API_KEY',
    if (messagingSenderId.isEmpty) 'FIREBASE_MESSAGING_SENDER_ID',
  ];

  FirebaseOptions get options => FirebaseOptions(
    apiKey: apiKey,
    appId: appId,
    messagingSenderId: messagingSenderId,
    projectId: projectId,
    storageBucket: storageBucket.isEmpty ? null : storageBucket,
  );
}
