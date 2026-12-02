import 'package:app_core/app_core.dart';

import '../../domain/entities/menu.dart';
import '../../domain/repositories/catalog_repository.dart';
import '../dto/menu_dto.dart';

/// Catalog repository against the platform backend
/// (`GET /api/v1/catalog/restaurants/{id}/menu`).
final class SpringBootCatalogRepository implements CatalogRepository {
  const SpringBootCatalogRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<RestaurantMenu> menuOf(String restaurantId) async {
    try {
      // An empty id means the server picks the restaurant from the token.
      final json = await _apiClient.getJson(
        restaurantId.isEmpty
            ? 'catalog/menu'
            : 'catalog/restaurants/$restaurantId/menu',
      );
      return MenuDto.fromJson(json).menu;
    } on ApiException catch (e) {
      throw CatalogException(
        e.statusCode == 404 ? 'restaurant_not_found' : 'server',
        e.message,
      );
    }
  }
}
