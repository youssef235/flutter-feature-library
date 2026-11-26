import 'package:feature_store_support/feature_store_support.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the defaults match module.yaml', () {
    const config = StoreSupportConfig();
    expect(config.quickRepliesEnabled, isTrue);
    expect(StoreSupportConfig.defaults.quickRepliesEnabled, isTrue);
  });

  test('fromMap parses the module.yaml value strings', () {
    expect(StoreSupportConfig.fromMap(const {}),
        const StoreSupportConfig());
    expect(
        StoreSupportConfig.fromMap(
            const {'quick_replies_enabled': 'no'}),
        const StoreSupportConfig(quickRepliesEnabled: false));
    expect(
        () => StoreSupportConfig.fromMap(
            const {'quick_replies_enabled': 'maybe'}),
        throwsArgumentError);
  });
}
