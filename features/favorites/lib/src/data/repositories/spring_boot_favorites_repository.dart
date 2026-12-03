import 'package:app_core/app_core.dart';

import '../../domain/entities/favorite_item.dart';
import '../../domain/repositories/favorites_repository.dart';
import '../dto/favorite_dto.dart';

/// Favorites repository against the platform backend
/// (`/api/v1/favorites/{userId}`).
final class SpringBootFavoritesRepository implements FavoritesRepository {
  const SpringBootFavoritesRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<List<FavoriteItem>> favoritesOf(String userId) async {
    try {
      final json = await _apiClient.getJson('favorites/$userId');
      return FavoriteDto.listFromEnvelope(json);
    } on ApiException catch (e) {
      throw FavoritesException('server', e.message);
    }
  }

  @override
  Future<List<FavoriteItem>> add(String userId, FavoriteItem item) async {
    try {
      final json = await _apiClient.postJson(
        'favorites/$userId',
        body: FavoriteDto.of(item).toJson(),
      );
      return FavoriteDto.listFromEnvelope(json);
    } on ApiException catch (e) {
      throw FavoritesException('server', e.message);
    }
  }

  @override
  Future<List<FavoriteItem>> remove(String userId, String itemId) async {
    try {
      final json = await _apiClient.deleteJson('favorites/$userId/$itemId');
      return FavoriteDto.listFromEnvelope(json);
    } on ApiException catch (e) {
      throw FavoritesException('server', e.message);
    }
  }
}
