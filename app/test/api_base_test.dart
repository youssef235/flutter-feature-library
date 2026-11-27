import 'package:banna_app/api_base.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every input shape gives https://host/api/v1/', () {
    const want = 'https://h.example.app/api/v1/';
    for (final raw in [
      'https://h.example.app',
      'https://h.example.app/',
      'https://h.example.app//',
      'https://h.example.app/api/v1',
      'https://h.example.app/api/v1/',
      'https://h.example.app/api/v1//',
      'https://h.example.app/api/v1/api/v1',
      ' https://h.example.app/api/v1 ',
    ]) {
      expect(apiBaseWithVersion(raw), want, reason: raw);
    }
  });

  test('a path after the host is kept', () {
    expect(
      apiBaseWithVersion('https://h.example.app/x/api/v1'),
      'https://h.example.app/x/api/v1/',
    );
  });
}
