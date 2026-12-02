import 'dart:convert';

import 'package:app_core/app_core.dart';
import 'package:feature_catalog/feature_catalog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Map<String, dynamic> _menuJson() => {
  'restaurant': {
    'id': 'rest-x',
    'name': 'مطعم تجريبي',
    'cuisines': 'برجر',
    'rating': 4.5,
    'ratingCount': 10,
    'deliveryTime': '٢٥ دقيقة',
    'deliveryFee': 10.0,
  },
  'categories': [
    {'id': 'c1', 'name': 'برجر'},
  ],
  'items': <Map<String, dynamic>>[],
};

void main() {
  Future<String> pathFor(String restaurantId) async {
    String? path;
    final repo = SpringBootCatalogRepository(
      apiClient: HttpApiClient(
        baseUrl: 'https://api.example.com/api/v1/',
        client: MockClient((request) async {
          path = request.url.path;
          return http.Response(
            jsonEncode(_menuJson()),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      ),
    );
    await repo.menuOf(restaurantId);
    return path!;
  }

  test(
    'an empty restaurant id asks GET catalog/menu (the token decides)',
    () async {
      expect(await pathFor(''), '/api/v1/catalog/menu');
    },
  );

  test(
    'an explicit restaurant id keeps the old per-restaurant route',
    () async {
      expect(await pathFor('r9'), '/api/v1/catalog/restaurants/r9/menu');
    },
  );
}
