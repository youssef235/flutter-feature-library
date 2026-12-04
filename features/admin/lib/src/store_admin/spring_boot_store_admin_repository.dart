import 'package:app_core/app_core.dart';

import '../domain/entities/admin_collection.dart' show AdminPickedImage;
import 'store_admin.dart';

/// Store admin against `/api/v1/store-admin/{appId}/...` with the owner's
/// platform token (the host client carries it). Lists answer
/// `{items,page,size,total}`; POST is 201, DELETE 204, errors `{message,code}`.
final class SpringBootStoreAdminRepository implements StoreAdminRepository {
  const SpringBootStoreAdminRepository({
    required ApiClient apiClient,
    this.pageBase = storeAdminPageBase,
    this.pageSize = storeAdminPageSize,
  }) : _api = apiClient;

  final ApiClient _api;
  final int pageBase;
  final int pageSize;

  String _base(String appId) => 'store-admin/${Uri.encodeComponent(appId)}';
  static String _contentType(String filename) {
    final f = filename.toLowerCase();
    if (f.endsWith('.png')) return 'image/png';
    if (f.endsWith('.webp')) return 'image/webp';
    return 'image/jpeg';
  }

  @override
  Future<String> uploadImage(String appId, AdminPickedImage image) async {
    final api = _api;
    if (api is! MultipartApiClient) {
      throw const StoreAdminException('UNSUPPORTED', 'رفع الصور مش متاح هنا.');
    }
    try {
      // The platform's media endpoint: multipart `file`, 201 with {id, url,
      // bytes}. The returned url is what the app stores and shows; it is never
      // rebuilt from the id, because the read path is the server's to decide.
      final json = await (api as MultipartApiClient).postMultipart(
        'media/upload',
        field: 'file',
        filename: image.filename,
        bytes: image.bytes,
        contentType: _contentType(image.filename),
      );
      final url = json['url'] as String?;
      if (url == null || url.isEmpty) {
        throw const StoreAdminException(
          'SERVER',
          'السيرفر مرجّعش رابط الصورة.',
        );
      }
      return url;
    } on ApiException catch (e) {
      throw switch (e.code) {
        'MEDIA_TYPE_UNSUPPORTED' => const StoreAdminException(
          'MEDIA_TYPE_UNSUPPORTED',
          'نوع الصورة مش مدعوم. المسموح: PNG أو JPEG أو WebP أو GIF.',
        ),
        'MEDIA_TOO_LARGE' => const StoreAdminException(
          'MEDIA_TOO_LARGE',
          'الصورة أكبر من ٥ ميجا. صغّرها وارفعها تاني.',
        ),
        'MEDIA_EMPTY' => const StoreAdminException(
          'MEDIA_EMPTY',
          'الملف فاضي. اختار صورة تانية.',
        ),
        _ => _failure(e),
      };
    }
  }

  String _id(String id) => Uri.encodeComponent(id);

  StoreAdminException _failure(ApiException e) {
    final code = e.code ?? 'SERVER';
    return switch (e.statusCode) {
      401 => const StoreAdminException('UNAUTHORIZED', 'سجّل دخولك الأول.'),
      403 => const StoreAdminException(
        'NOT_APP_OWNER',
        'مش مسموح لك تدير المتجر ده.',
      ),
      404 => StoreAdminException(code, 'العنصر مش موجود.'),
      409 when code == 'CATEGORY_NOT_EMPTY' => const StoreAdminException(
        'CATEGORY_NOT_EMPTY',
        'القسم فيه منتجات، احذفها أو انقلها الأول.',
      ),
      409 => StoreAdminException(code, 'مينفعش تغيّر حالة الطلب لكده.'),
      _ => StoreAdminException(code, e.message),
    };
  }

  Future<T> _guard<T>(Future<T> Function() run) async {
    try {
      return await run();
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  Future<List<Map<String, dynamic>>> _list(String path) => _guard(() async {
    final all = <Map<String, dynamic>>[];
    var page = pageBase;
    while (true) {
      final json = await _api.getJson('$path?page=$page&size=$pageSize');
      final items = [
        for (final e in (json['items'] as List<dynamic>? ?? const []))
          e as Map<String, dynamic>,
      ];
      all.addAll(items);
      final total = (json['total'] as num?)?.toInt() ?? all.length;
      if (items.isEmpty || all.length >= total) return all;
      page++;
    }
  });

  static double _d(Object? v) => (v as num?)?.toDouble() ?? 0;
  static List<String> _strs(Object? v) => [
    for (final e in (v as List<dynamic>? ?? const [])) '$e',
  ];

  StoreAdminCategory _cat(Map<String, dynamic> j) => StoreAdminCategory(
    id: j['id'] as String,
    name: j['name'] as String? ?? '',
    subtitle: j['subtitle'] as String? ?? '',
    productCount: (j['productCount'] as num?)?.toInt() ?? 0,
    position: (j['position'] as num?)?.toInt(),
    iconKey: j['iconKey'] as String?,
    imageUrl: j['imageUrl'] as String?,
  );

  StoreAdminProduct _prod(Map<String, dynamic> j) => StoreAdminProduct(
    id: j['id'] as String,
    categoryId: j['categoryId'] as String? ?? '',
    name: j['name'] as String? ?? '',
    brand: j['brand'] as String? ?? '',
    description: j['description'] as String? ?? '',
    price: _d(j['price']),
    oldPrice: j['oldPrice'] == null ? null : _d(j['oldPrice']),
    isNew: j['isNew'] == true,
    sizes: _strs(j['sizes']),
    colors: _strs(j['colors']),
    imageUrl: j['imageUrl'] as String?,
    rating: _d(j['rating']),
    ratingCount: (j['ratingCount'] as num?)?.toInt() ?? 0,
    soldCount: (j['soldCount'] as num?)?.toInt() ?? 0,
  );

  StoreAdminOrder _order(Map<String, dynamic> j) => StoreAdminOrder(
    orderId: j['orderId'] as String,
    number: '${j['number'] ?? ''}',
    status:
        StoreOrderStatus.parse(j['status'] as String?) ??
        StoreOrderStatus.preparing,
    userId: j['userId'] as String? ?? '',
    placedOn: j['placedOn'] as String? ?? '',
    etaLabel: j['etaLabel'] as String? ?? '',
    itemCount: (j['itemCount'] as num?)?.toInt() ?? 0,
    total: _d(j['total']),
    couponCode: j['couponCode'] as String?,
  );

  Map<String, Object?> _catBody(StoreAdminCategoryInput i) => {
    'name': i.name.trim(),
    'subtitle': i.subtitle,
    if (i.position != null) 'position': i.position,
    'iconKey': i.iconKey,
    'imageUrl': i.imageUrl,
  };

  Map<String, Object?> _prodBody(StoreAdminProductInput i) => {
    'categoryId': i.categoryId,
    'name': i.name.trim(),
    'brand': i.brand,
    'description': i.description,
    'price': i.price,
    if (i.oldPrice != null) 'oldPrice': i.oldPrice,
    'isNew': i.isNew,
    'sizes': i.sizes,
    'colors': i.colors,
    if (i.imageUrl != null && i.imageUrl!.trim().isNotEmpty)
      'imageUrl': i.imageUrl!.trim(),
  };

  @override
  Future<List<StoreAdminCategory>> categories(String appId) async => [
    for (final j in await _list('${_base(appId)}/categories')) _cat(j),
  ];

  @override
  Future<StoreAdminCategory> createCategory(
    String appId,
    StoreAdminCategoryInput input,
  ) => _guard(
    () async => _cat(
      await _api.postJson('${_base(appId)}/categories', body: _catBody(input)),
    ),
  );

  @override
  Future<StoreAdminCategory> updateCategory(
    String appId,
    String id,
    StoreAdminCategoryInput input,
  ) => _guard(
    () async => _cat(
      await _api.putJson(
        '${_base(appId)}/categories/${_id(id)}',
        body: _catBody(input),
      ),
    ),
  );

  @override
  Future<void> deleteCategory(String appId, String id) => _guard(() async {
    await _api.deleteJson('${_base(appId)}/categories/${_id(id)}');
  });

  @override
  Future<List<StoreAdminProduct>> products(String appId) async => [
    for (final j in await _list('${_base(appId)}/products')) _prod(j),
  ];

  @override
  Future<StoreAdminProduct> createProduct(
    String appId,
    StoreAdminProductInput input,
  ) => _guard(
    () async => _prod(
      await _api.postJson('${_base(appId)}/products', body: _prodBody(input)),
    ),
  );

  @override
  Future<StoreAdminProduct> updateProduct(
    String appId,
    String id,
    StoreAdminProductInput input,
  ) => _guard(
    () async => _prod(
      await _api.putJson(
        '${_base(appId)}/products/${_id(id)}',
        body: _prodBody(input),
      ),
    ),
  );

  @override
  Future<void> deleteProduct(String appId, String id) => _guard(() async {
    await _api.deleteJson('${_base(appId)}/products/${_id(id)}');
  });

  @override
  Future<List<StoreAdminOrder>> orders(String appId) async => [
    for (final j in await _list('${_base(appId)}/orders')) _order(j),
  ];

  @override
  Future<StoreAdminOrder> setOrderStatus(
    String appId,
    String orderId,
    StoreOrderStatus status,
  ) => _guard(
    () async => _order(
      await _api.patchJson(
        '${_base(appId)}/orders/${_id(orderId)}/status',
        body: {'status': status.wire},
      ),
    ),
  );
}
