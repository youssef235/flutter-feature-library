import 'package:banna_app/push/push_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a build with no defines reports itself unconfigured', () {
    final config = PushConfig.fromEnvironment();
    expect(config.isConfigured, isFalse);
    expect(config.missing, contains('FIREBASE_PROJECT_ID'));
    expect(config.missing, contains('FIREBASE_MESSAGING_SENDER_ID'));
  });

  test('every value present means configured, and options carry them', () {
    const config = PushConfig(
      projectId: 'p',
      appId: '1:2:android:3',
      apiKey: 'k',
      messagingSenderId: '2',
    );
    expect(config.isConfigured, isTrue);
    expect(config.missing, isEmpty);
    expect(config.options.projectId, 'p');
    expect(config.options.messagingSenderId, '2');
    expect(config.options.storageBucket, isNull);
  });
}
