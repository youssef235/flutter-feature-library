import 'package:feature_support/feature_support.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('defaults match module.yaml (quick_replies_enabled: yes)', () {
    expect(const SupportConfig().quickRepliesEnabled, isTrue);
    expect(SupportConfig.fromMap(const {}).quickRepliesEnabled, isTrue);
  });

  test('fromMap parses yes/no', () {
    expect(
      SupportConfig.fromMap(const {
        'quick_replies_enabled': 'no',
      }).quickRepliesEnabled,
      isFalse,
    );
    expect(
      SupportConfig.fromMap(const {
        'quick_replies_enabled': 'yes',
      }).quickRepliesEnabled,
      isTrue,
    );
  });

  test('fromMap rejects unknown values', () {
    expect(
      () => SupportConfig.fromMap(const {'quick_replies_enabled': 'maybe'}),
      throwsArgumentError,
    );
  });
}
