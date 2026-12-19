import 'package:app_core/app_core.dart';

double? _num(Object? v) => switch (v) {
  num n => n.toDouble(),
  String s => double.tryParse(s),
  _ => null,
};

int _int(Object? v) => switch (v) {
  num n => n.toInt(),
  String s => int.tryParse(s) ?? 0,
  _ => 0,
};

String _str(Object? v) => v is String ? v : '';

/// A menu section of a restaurant app, as `restaurant-admin` returns it.
class MenuCategory {
  const MenuCategory({
    required this.id,
    required this.name,
    required this.position,
  });

  final String id;
  final String name;
  final int position;

  static MenuCategory fromJson(Map<String, dynamic> j) => MenuCategory(
    id: _str(j['id']),
    name: _str(j['name']),
    position: _int(j['position']),
  );
}

/// One dish on the menu. The admin endpoint spells the price `pricePounds`;
/// the customer menu the app reads spells the same number `price`.
class MenuItem {
  const MenuItem({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.description,
    required this.price,
    required this.imageUrl,
    required this.badge,
    required this.calories,
    this.oldPrice,
    this.isNew = false,
  });

  final String id;
  final String categoryId;
  final String name;
  final String description;
  final double price;
  final String imageUrl;
  final String badge;
  final int? calories;

  /// The price before the discount; null when the dish is not on offer.
  final double? oldPrice;

  /// The owner marked the dish as newly added, so the app's home shows it in
  /// its "أضيف حديثًا" shelf.
  final bool isNew;

  static MenuItem fromJson(Map<String, dynamic> j) => MenuItem(
    id: _str(j['id']),
    categoryId: _str(j['categoryId']),
    name: _str(j['name']),
    description: _str(j['description']),
    price: _num(j['pricePounds']) ?? _num(j['price']) ?? 0,
    imageUrl: _str(j['imageUrl']),
    badge: _str(j['badge']),
    calories: j['calories'] is num ? (j['calories'] as num).toInt() : null,
    oldPrice: _num(j['oldPricePounds']),
    isNew: j['isNew'] == true,
  );
}

/// The restaurant menu endpoints: `/api/v1/restaurant-admin/{appId}`.
///
/// A restaurant app keeps a menu, not a store catalog, and its pages read and
/// write here. A store app keeps the `store-admin` endpoints instead; the two
/// never share a table, which is why the dashboard has to pick by app type.
class RestaurantAdminApi {
  RestaurantAdminApi(this._client);

  final HttpApiClient _client;

  static String _base(String appId) =>
      '/api/v1/restaurant-admin/${Uri.encodeComponent(appId)}';

  Future<List<MenuCategory>> categories(String appId) async {
    final raw = await _client.getJsonAny('${_base(appId)}/categories');
    if (raw is! List) return const [];
    return [
      for (final e in raw)
        if (e is Map<String, dynamic>) MenuCategory.fromJson(e),
    ];
  }

  Future<MenuCategory> createCategory(String appId, String name) async =>
      MenuCategory.fromJson(
        await _client.postJson(
          '${_base(appId)}/categories',
          body: {'name': name},
        ),
      );

  Future<MenuCategory> updateCategory(
    String appId,
    String id,
    Map<String, dynamic> patch,
  ) async => MenuCategory.fromJson(
    await _client.putJson(
      '${_base(appId)}/categories/${Uri.encodeComponent(id)}',
      body: patch,
    ),
  );

  Future<void> deleteCategory(String appId, String id) async {
    await _client.deleteJson(
      '${_base(appId)}/categories/${Uri.encodeComponent(id)}',
    );
  }

  Future<List<MenuItem>> items(String appId) async {
    final raw = await _client.getJsonAny('${_base(appId)}/items');
    if (raw is! List) return const [];
    return [
      for (final e in raw)
        if (e is Map<String, dynamic>) MenuItem.fromJson(e),
    ];
  }

  Future<MenuItem> createItem(String appId, Map<String, dynamic> body) async =>
      MenuItem.fromJson(
        await _client.postJson('${_base(appId)}/items', body: body),
      );

  /// Partial update: only the keys in [patch] change on the server.
  Future<MenuItem> updateItem(
    String appId,
    String id,
    Map<String, dynamic> patch,
  ) async => MenuItem.fromJson(
    await _client.putJson(
      '${_base(appId)}/items/${Uri.encodeComponent(id)}',
      body: patch,
    ),
  );

  Future<void> deleteItem(String appId, String id) async {
    await _client.deleteJson(
      '${_base(appId)}/items/${Uri.encodeComponent(id)}',
    );
  }

  /// Uploads a picture through the platform media endpoint and returns the URL
  /// the item keeps. The same endpoint the store pages use.
  Future<String> uploadImage({
    required List<int> bytes,
    required String filename,
    required String contentType,
    String? appId,
  }) async {
    final body = await _client.postMultipart(
      '/api/v1/media/upload',
      field: 'file',
      filename: filename,
      bytes: bytes,
      contentType: contentType,
      fields: appId == null ? null : {'appId': appId},
    );
    final url = _str(body['url']);
    if (url.isEmpty) {
      throw const ApiException('رد غير متوقع من السيرفر');
    }
    return url;
  }
}
