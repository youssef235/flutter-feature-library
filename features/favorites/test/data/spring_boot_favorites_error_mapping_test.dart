import 'package:app_core/app_core.dart';
import 'package:feature_favorites/feature_favorites.dart';
import 'package:flutter_test/flutter_test.dart';

/// favoritesOf must turn a transport failure (ApiException) into a
/// FavoritesException: the cubit catches only FavoritesException, so a raw
/// ApiException used to escape the unawaited loadFor and leave the
/// favorites screen on an endless spinner.
class _Api implements ApiClient {
  _Api(this.failure);

  final ApiException failure;

  @override
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? headers,
  }) async => throw failure;

  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  const failure = ApiException('تعذّر الاتصال بالسيرفر. جرّب مرة تانية.');
  final repo = SpringBootFavoritesRepository(apiClient: _Api(failure));

  test(
    'favoritesOf maps ApiException to FavoritesException with the message',
    () {
      expect(
        () => repo.favoritesOf('u'),
        throwsA(
          isA<FavoritesException>()
              .having((e) => e.code, 'code', 'server')
              .having((e) => e.message, 'message', failure.message),
        ),
      );
    },
  );
}
