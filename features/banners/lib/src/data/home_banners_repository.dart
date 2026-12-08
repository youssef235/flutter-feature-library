import 'package:app_core/app_core.dart';

import '../domain/entities/home_banner.dart';

/// A strip that could not be read. The home shows nothing rather than a broken
/// picture, so this only ever reaches a caller that asked for it.
final class HomeBannersException implements Exception {
  const HomeBannersException(this.message, {this.code});

  final String message;

  /// The server's machine-readable code from the body (`code`, else `error`),
  /// such as FEATURE_NOT_ENABLED. Null when the body carries none. The status
  /// alone cannot be trusted for that case: banners answer 409 and the other
  /// paths 403, both with the same code.
  final String? code;

  @override
  String toString() => message;
}

abstract interface class HomeBannersRepository {
  /// The app's banners in display order.
  Future<List<HomeBanner>> home();
}

/// Reads the app's own token: `appId` comes from the token, never the caller.
final class HttpHomeBannersRepository implements HomeBannersRepository {
  const HttpHomeBannersRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<List<HomeBanner>> home() async {
    try {
      final json = await _apiClient.getJson('app-banners/home');
      final items = json['items'];
      if (items is! List) return const [];
      return [
        for (final e in items)
          if (e is Map<String, dynamic>)
            HomeBanner(
              id: e['id'] is String ? e['id'] as String : '',
              imageUrl: e['imageUrl'] is String ? e['imageUrl'] as String : '',
              title: e['title'] is String ? e['title'] as String : '',
              subtitle: e['subtitle'] is String ? e['subtitle'] as String : '',
              target: e['target'] is String ? e['target'] as String : '',
            ),
      ];
    } on ApiException catch (e) {
      throw HomeBannersException(e.message, code: e.code);
    }
  }
}

/// No server behind the feature: an empty strip, never a made-up banner.
final class EmptyHomeBannersRepository implements HomeBannersRepository {
  const EmptyHomeBannersRepository();

  @override
  Future<List<HomeBanner>> home() async => const [];
}
