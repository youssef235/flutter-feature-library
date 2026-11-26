import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InMemoryKeyValueStore', () {
    test('round-trips values and deletes keys', () async {
      final store = InMemoryKeyValueStore();
      expect(store.read('missing'), isNull);

      await store.write('token', 'abc');
      expect(store.read('token'), 'abc');

      await store.write('token', 'def');
      expect(store.read('token'), 'def');

      await store.delete('token');
      expect(store.read('token'), isNull);
    });
  });
}
