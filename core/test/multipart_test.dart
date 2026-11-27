import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  test('postMultipart sends the file with bearer and content type', () async {
    late http.BaseRequest seen;
    final client = HttpApiClient(
      baseUrl: 'https://b/api/v1/',
      client: MockClient.streaming((request, body) async {
        seen = request;
        final bytes = await body.expand((e) => e).toList();
        expect(
          utf8.decode(bytes, allowMalformed: true),
          contains('filename="a.png"'),
        );
        return http.StreamedResponse(
          Stream.value(utf8.encode('{"imageUrl":"u","id":"m"}')),
          201,
        );
      }),
    )..bearerToken = 't1';
    final json = await client.postMultipart(
      'admin/apps/a/media',
      field: 'file',
      filename: 'a.png',
      bytes: const [1, 2, 3],
      contentType: 'image/png',
    );
    expect(json['imageUrl'], 'u');
    expect(seen.url.toString(), 'https://b/api/v1/admin/apps/a/media');
    expect(seen.headers['authorization'], 'Bearer t1');
    expect(seen.headers['content-type'], startsWith('multipart/form-data'));
  });

  test('postMultipart maps a 413 to an ApiException', () async {
    final client = HttpApiClient(
      baseUrl: 'https://b/api/v1/',
      client: MockClient.streaming((request, body) async {
        await body.drain<void>();
        return http.StreamedResponse(
          Stream.value(
            utf8.encode('{"message":"big","code":"IMAGE_TOO_LARGE"}'),
          ),
          413,
        );
      }),
    );
    await expectLater(
      client.postMultipart(
        'm',
        field: 'file',
        filename: 'a.png',
        bytes: const [1],
        contentType: 'image/png',
      ),
      throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 413)),
    );
  });
}
