import '../../store_catalog_strings.dart';
import 'package:app_core/app_core.dart';

import '../../domain/entities/store_product.dart';
import '../../domain/entities/store_review.dart';
import '../../domain/repositories/store_catalog_repository.dart';
import '../dto/store_dto.dart';

/// Store catalog repository against the platform backend
/// (`/api/v1/store/...`).
final class SpringBootStoreCatalogRepository implements StoreCatalogRepository {
  const SpringBootStoreCatalogRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  StoreCatalogException _failure(ApiException e) => switch (e.statusCode) {
    404 => StoreCatalogException(
      'not_found',
      StoreCatalogStrings.forAppLanguage.notFound,
    ),
    _ => StoreCatalogException('server', e.message),
  };

  @override
  Future<StoreHome> home() async {
    try {
      final json = await _apiClient.getJson('store/home');
      return StoreHomeDto.fromJson(json).home;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<List<StoreProduct>> products(String categoryId, StoreSort sort) async {
    try {
      final json = await _apiClient.getJson(
        'store/categories/$categoryId/products?sort=${sort.wire}',
      );
      return StoreProductListDto.fromJson(json).products;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<List<StoreProduct>> allProducts(StoreSort sort) async {
    try {
      final home = await this.home();
      final byId = <String, StoreProduct>{};
      for (final category in home.categories) {
        for (final p in await products(category.id, sort)) {
          byId[p.id] = p;
        }
      }
      return sortProducts(byId.values.toList(), sort);
    } on StoreCatalogException {
      rethrow;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<List<StoreProduct>> search(String query, StoreSort sort) async {
    try {
      // The published contract for this route carries the text only, so the
      // sort the chips promise is applied here over the rows the server sent.
      final json = await _apiClient.getJson(
        'store/search?q=${Uri.encodeQueryComponent(query)}',
      );
      return sortProducts(StoreProductListDto.fromJson(json).products, sort);
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<StoreProduct> product(String productId) async {
    try {
      final json = await _apiClient.getJson('store/products/$productId');
      return StoreProductDto.fromJson(json).product;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<StoreReviewSummary> reviewSummary(String productId) async {
    try {
      final json = await _apiClient.getJson(
        'store/products/$productId/reviews/summary',
      );
      return StoreReviewSummaryDto.fromJson(json).summary;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<StoreReview> submitReview(
    String productId, {
    required int stars,
    required String text,
  }) async {
    try {
      final json = await _apiClient.postJson(
        'store/products/$productId/reviews',
        body: {'rating': stars, 'text': text},
      );
      return StoreReviewsDto.reviewFromJson(
        json['review'] as Map<String, dynamic>? ?? const {},
      );
    } on ApiException catch (e) {
      if (e.statusCode == 403) {
        throw StoreCatalogException(
          'not_purchased',
          e.message.isEmpty
              ? StoreCatalogStrings.forAppLanguage.mustBuyProduct
              : e.message,
        );
      }
      if (e.statusCode == 400) {
        throw StoreCatalogException(
          'invalid_rating',
          e.message.isEmpty
              ? StoreCatalogStrings.forAppLanguage.pickRating
              : e.message,
        );
      }
      throw _failure(e);
    }
  }

  @override
  Future<List<StoreReview>> reviews(
    String productId, {
    String filter = 'newest',
    String? sizeLabel,
  }) async {
    try {
      var path = 'store/products/$productId/reviews?filter=$filter';
      if (sizeLabel != null && sizeLabel.isNotEmpty) {
        path += '&size=${Uri.encodeQueryComponent(sizeLabel)}';
      }
      final json = await _apiClient.getJson(path);
      return StoreReviewsDto.fromJson(json).reviews;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }
}
