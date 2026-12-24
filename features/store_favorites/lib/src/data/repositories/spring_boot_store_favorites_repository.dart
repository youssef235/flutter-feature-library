import 'package:app_core/app_core.dart';

import '../../domain/entities/store_favorite.dart';
import '../../store_favorites_strings.dart';
import '../../domain/repositories/store_favorites_repository.dart';

/// Store favorites against the platform backend: the generic favorites
/// endpoints (`/api/v1/favorites/...`) carry the ids, and each product's
/// display data comes from the store catalog endpoint
/// (`/api/v1/store/products/{id}`) — data composition over the wire,
/// never a feature import (rule 11).
final class SpringBootStoreFavoritesRepository
    implements StoreFavoritesRepository {
  const SpringBootStoreFavoritesRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  StoreFavoritesException _failure(ApiException e) => switch (e.statusCode) {
    404 => StoreFavoritesException(
      'not_found',
      StoreFavoritesStrings.forAppLanguage.notFound,
    ),
    // A store that has no favorites feature answers 403 FEATURE_NOT_ENABLED.
    // That is the app's configuration, not a customer's failure: the heart
    // stays empty and says nothing.
    _ when e.code == 'FEATURE_NOT_ENABLED' => StoreFavoritesException(
      'feature_disabled',
      StoreFavoritesStrings.forAppLanguage.disabled,
    ),
    _ => StoreFavoritesException('server', e.message),
  };

  @override
  Future<List<StoreFavoriteProduct>> favorites(String userId) async {
    try {
      final json = await _apiClient.getJson(
        'favorites/${Uri.encodeComponent(userId)}',
      );
      final items =
          (json['favorites'] as List<dynamic>? ??
                  json['items'] as List<dynamic>? ??
                  const [])
              .map(
                (e) =>
                    (e as Map<String, dynamic>)['itemId'] as String? ??
                    e['id'] as String? ??
                    '',
              )
              .where((id) => id.isNotEmpty);
      final products = <StoreFavoriteProduct>[];
      for (final id in items) {
        try {
          final p = await _apiClient.getJson('store/products/$id');
          products.add(
            StoreFavoriteProduct(
              productId: id,
              name: p['name'] as String? ?? '',
              brand: p['brand'] as String? ?? '',
              price: (p['price'] as num? ?? 0).toDouble(),
              iconKey: p['iconKey'] as String?,
              categoryIconKey:
                  p['categoryIconKey'] as String? ??
                  (p['category'] as Map<String, dynamic>?)?['iconKey']
                      as String?,
              imageUrl: p['imageUrl'] as String?,
            ),
          );
        } on ApiException {
          // A favorite whose product left the catalog is skipped.
        }
      }
      return products;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<void> add(
    String userId, {
    required String productId,
    required String name,
    required double price,
    required double rating,
  }) async {
    try {
      await _apiClient.postJson(
        'favorites/${Uri.encodeComponent(userId)}',
        body: {
          'itemId': productId,
          'itemName': name,
          'price': price,
          'rating': rating.clamp(0, 5),
        },
      );
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<void> remove(String userId, String productId) async {
    try {
      await _apiClient.deleteJson(
        'favorites/${Uri.encodeComponent(userId)}'
        '/${Uri.encodeComponent(productId)}',
      );
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }
}
