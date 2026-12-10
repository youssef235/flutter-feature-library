import 'package:app_core/app_core.dart';

/// One page of a paged endpoint: `{items, page, size, total}`.
class Paged<T> {
  const Paged({
    required this.items,
    required this.page,
    required this.size,
    required this.total,
  });

  final List<T> items;
  final int page;
  final int size;
  final int total;

  bool get hasNext => (page + 1) * size < total;
  bool get hasPrev => page > 0;

  /// 1-based number of the first row on this page, for «عرض X من Y».
  int get firstRow => items.isEmpty ? 0 : page * size + 1;
  int get lastRow => page * size + items.length;
}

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

List<String> _strings(Object? v) => v is List
    ? [
        for (final e in v)
          if (e is String) e,
      ]
    : const <String>[];

/// A product as `store-admin` returns it. `rating`, `ratingCount` and
/// `soldCount` are produced by customers: the page shows them and never sends
/// them.
class StoreProduct {
  const StoreProduct({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.brand,
    required this.description,
    required this.price,
    required this.oldPrice,
    required this.rating,
    required this.ratingCount,
    required this.soldCount,
    required this.isNew,
    required this.sizes,
    required this.colors,
    required this.imageUrl,
  });

  final String id;
  final String categoryId;
  final String name;
  final String brand;
  final String description;
  final double price;
  final double? oldPrice;
  final double rating;
  final int ratingCount;
  final int soldCount;
  final bool isNew;
  final List<String> sizes;
  final List<String> colors;
  final String imageUrl;

  static StoreProduct fromJson(Map<String, dynamic> j) => StoreProduct(
    id: _str(j['id']),
    categoryId: _str(j['categoryId']),
    name: _str(j['name']),
    brand: _str(j['brand']),
    description: _str(j['description']),
    price: _num(j['price']) ?? 0,
    oldPrice: _num(j['oldPrice']),
    rating: _num(j['rating']) ?? 0,
    ratingCount: _int(j['ratingCount']),
    soldCount: _int(j['soldCount']),
    isNew: j['isNew'] == true,
    sizes: _strings(j['sizes']),
    colors: _strings(j['colors']),
    imageUrl: _str(j['imageUrl']),
  );
}

/// A category as `store-admin` returns it.
class StoreCategory {
  const StoreCategory({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.productCount,
    required this.position,
    required this.iconKey,
    required this.imageUrl,
  });

  final String id;
  final String name;
  final String subtitle;
  final int productCount;
  final int position;
  final String iconKey;
  final String imageUrl;

  static StoreCategory fromJson(Map<String, dynamic> j) => StoreCategory(
    id: _str(j['id']),
    name: _str(j['name']),
    subtitle: _str(j['subtitle']),
    productCount: _int(j['productCount']),
    position: _int(j['position']),
    iconKey: _str(j['iconKey']),
    imageUrl: _str(j['imageUrl']),
  );
}

/// One banner of the multi-banner feature. `target` is read-only and tells the
/// app which screen a tap opens.
class StoreBanner {
  const StoreBanner({
    required this.id,
    required this.imageUrl,
    required this.title,
    required this.subtitle,
    required this.position,
    required this.target,
  });

  final String id;
  final String imageUrl;
  final String title;
  final String subtitle;
  final int position;
  final String target;

  static StoreBanner fromJson(Map<String, dynamic> j) => StoreBanner(
    id: _str(j['id']),
    imageUrl: _str(j['imageUrl']),
    title: _str(j['title']),
    subtitle: _str(j['subtitle']),
    position: _int(j['position']),
    target: _str(j['target']),
  );
}

/// The store template's older single banner.
class StoreLegacyBanner {
  const StoreLegacyBanner({
    required this.imageUrl,
    required this.title,
    required this.subtitle,
    required this.ctaLabel,
  });

  const StoreLegacyBanner.empty()
    : imageUrl = '',
      title = '',
      subtitle = '',
      ctaLabel = '';

  final String imageUrl;
  final String title;
  final String subtitle;
  final String ctaLabel;

  bool get isEmpty => imageUrl.isEmpty;

  static StoreLegacyBanner fromJson(Map<String, dynamic> j) =>
      StoreLegacyBanner(
        imageUrl: _str(j['imageUrl']),
        title: _str(j['title']),
        subtitle: _str(j['subtitle']),
        ctaLabel: _str(j['ctaLabel']),
      );
}

/// A notification the owner already sent.
class StoreNotification {
  const StoreNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.read,
  });

  final String id;
  final String userId;
  final String title;
  final String body;
  final DateTime? createdAt;
  final bool read;

  static StoreNotification fromJson(Map<String, dynamic> j) =>
      StoreNotification(
        id: _str(j['id']),
        userId: _str(j['userId']),
        title: _str(j['title']),
        body: _str(j['body']),
        createdAt: DateTime.tryParse(_str(j['createdAt'])),
        read: j['read'] == true,
      );
}

/// What a send actually did. `sent` is true only when the push provider took at
/// least one message; [reason] says why when it did not.
class StoreSendResult {
  const StoreSendResult({
    required this.sent,
    required this.count,
    required this.devices,
    required this.accepted,
    required this.reason,
  });

  final bool sent;
  final int count;
  final int devices;
  final int accepted;
  final String? reason;

  static StoreSendResult fromJson(Map<String, dynamic> j) => StoreSendResult(
    sent: j['sent'] == true,
    count: _int(j['count']),
    devices: _int(j['devices']),
    accepted: _int(j['accepted']),
    reason: j['reason'] is String ? j['reason'] as String : null,
  );
}

/// Whether one payment secret is stored, and its last four characters. The
/// value itself never leaves the server.
class PaymentFieldStatus {
  const PaymentFieldStatus({required this.configured, required this.last4});

  final bool configured;
  final String? last4;

  static PaymentFieldStatus fromJson(Object? v) {
    if (v is! Map) {
      return const PaymentFieldStatus(configured: false, last4: null);
    }
    return PaymentFieldStatus(
      configured: v['configured'] == true,
      last4: v['last4'] is String ? v['last4'] as String : null,
    );
  }
}

/// The app's Paymob keys, as the server describes them.
class PaymentSettingsView {
  const PaymentSettingsView({
    required this.appId,
    required this.configured,
    required this.source,
    required this.fields,
    this.provider,
    this.mode,
  });

  final String appId;
  final bool configured;

  /// Which gateway the server itself pays through, when it says so, and
  /// whether it is in `sandbox` or `live`. Absent from the documented read
  /// shape, so the page shows the line only when the answer carries them.
  final String? provider;
  final String? mode;

  /// `app` when this app has its own keys, `server` when it uses the
  /// platform's.
  final String source;
  final Map<String, PaymentFieldStatus> fields;

  PaymentFieldStatus field(String key) =>
      fields[key] ?? const PaymentFieldStatus(configured: false, last4: null);

  static PaymentSettingsView fromJson(Map<String, dynamic> j) {
    final raw = j['fields'];
    return PaymentSettingsView(
      appId: _str(j['appId']),
      configured: j['configured'] == true,
      source: _str(j['source']).isEmpty ? 'server' : _str(j['source']),
      provider: j['provider'] is String ? j['provider'] as String : null,
      mode: j['mode'] is String ? j['mode'] as String : null,
      fields: {
        if (raw is Map)
          for (final e in raw.entries)
            '${e.key}': PaymentFieldStatus.fromJson(e.value),
      },
    );
  }
}

/// What «اختبار الاتصال» answered.
class PaymentTestResult {
  const PaymentTestResult({
    required this.ok,
    required this.provider,
    required this.status,
    required this.message,
  });

  final bool ok;
  final String provider;
  final int status;
  final String message;

  static PaymentTestResult fromJson(Map<String, dynamic> j) =>
      PaymentTestResult(
        ok: j['ok'] == true,
        provider: _str(j['provider']),
        status: _int(j['status']),
        message: _str(j['message']),
      );
}

/// The store-admin, banner, notification and payment endpoints the dashboard
/// pages use. Every call carries the signed-in owner's session token, which the
/// shared client already holds; the server resolves the app from the path and
/// checks the caller owns it.
class StoreAdminApi {
  StoreAdminApi(this._client);

  final HttpApiClient _client;

  static String _app(String appId) =>
      _base('store-admin', appId);

  /// The admin family a call goes to. Everything store-specific lives on
  /// `store-admin`; the notification routes exist on every family, so a
  /// bookings or restaurant app has to name its own family or the server
  /// answers 403 FEATURE_NOT_ENABLED for a store feature it does not have.
  static String _base(String family, String appId) =>
      '/api/v1/$family/${Uri.encodeComponent(appId)}';

  static Paged<T> _page<T>(
    Map<String, dynamic> body,
    T Function(Map<String, dynamic>) parse,
    int page,
    int size,
  ) {
    final raw = body['items'];
    final items = <T>[
      if (raw is List)
        for (final e in raw)
          if (e is Map<String, dynamic>) parse(e),
    ];
    return Paged<T>(
      items: items,
      page: body['page'] is num ? (body['page'] as num).toInt() : page,
      size: body['size'] is num ? (body['size'] as num).toInt() : size,
      total: body['total'] is num
          ? (body['total'] as num).toInt()
          : items.length,
    );
  }

  // ---------------------------------------------------------------- products

  Future<Paged<StoreProduct>> products(
    String appId, {
    int page = 0,
    int size = 20,
  }) async => _page(
    await _client.getJson('${_app(appId)}/products?page=$page&size=$size'),
    StoreProduct.fromJson,
    page,
    size,
  );

  Future<StoreProduct> createProduct(
    String appId,
    Map<String, dynamic> body,
  ) async => StoreProduct.fromJson(
    await _client.postJson('${_app(appId)}/products', body: body),
  );

  /// Partial update: only the keys in [patch] change on the server.
  Future<StoreProduct> updateProduct(
    String appId,
    String id,
    Map<String, dynamic> patch,
  ) async => StoreProduct.fromJson(
    await _client.putJson(
      '${_app(appId)}/products/${Uri.encodeComponent(id)}',
      body: patch,
    ),
  );

  Future<void> deleteProduct(String appId, String id) async {
    await _client.deleteJson(
      '${_app(appId)}/products/${Uri.encodeComponent(id)}',
    );
  }

  // -------------------------------------------------------------- categories

  Future<Paged<StoreCategory>> categories(
    String appId, {
    int page = 0,
    int size = 50,
  }) async => _page(
    await _client.getJson('${_app(appId)}/categories?page=$page&size=$size'),
    StoreCategory.fromJson,
    page,
    size,
  );

  Future<StoreCategory> createCategory(
    String appId,
    Map<String, dynamic> body,
  ) async => StoreCategory.fromJson(
    await _client.postJson('${_app(appId)}/categories', body: body),
  );

  Future<StoreCategory> updateCategory(
    String appId,
    String id,
    Map<String, dynamic> patch,
  ) async => StoreCategory.fromJson(
    await _client.putJson(
      '${_app(appId)}/categories/${Uri.encodeComponent(id)}',
      body: patch,
    ),
  );

  Future<void> deleteCategory(String appId, String id) async {
    await _client.deleteJson(
      '${_app(appId)}/categories/${Uri.encodeComponent(id)}',
    );
  }

  /// The icon names the category picker offers.
  Future<List<String>> iconKeys() async {
    final body = await _client.getJson('/api/v1/icon-keys');
    final raw = body['keys'];
    return [
      if (raw is List)
        for (final e in raw)
          if (e is String) e,
    ];
  }

  /// Loads the demo catalog. Only works while the store is empty; a second call
  /// is refused by the server.
  Future<Map<String, int>> demoContent(String appId) async {
    final body = await _client.postJson('${_app(appId)}/demo-content');
    return {
      'categories': _int(body['categories']),
      'products': _int(body['products']),
    };
  }

  // ----------------------------------------------------------------- banners

  Future<(List<StoreBanner>, String)> banners(
    String userId,
    String appId,
  ) async {
    final body = await _client.getJson(
      '/api/v1/apps/${Uri.encodeComponent(userId)}'
      '/${Uri.encodeComponent(appId)}/banners',
    );
    final raw = body['items'];
    return (
      [
        if (raw is List)
          for (final e in raw)
            if (e is Map<String, dynamic>) StoreBanner.fromJson(e),
      ],
      _str(body['target']),
    );
  }

  Future<StoreBanner> createBanner(
    String userId,
    String appId,
    Map<String, dynamic> body,
  ) async => StoreBanner.fromJson(
    await _client.postJson(
      '/api/v1/apps/${Uri.encodeComponent(userId)}'
      '/${Uri.encodeComponent(appId)}/banners',
      body: body,
    ),
  );

  Future<StoreBanner> updateBanner(
    String userId,
    String appId,
    String bannerId,
    Map<String, dynamic> patch,
  ) async => StoreBanner.fromJson(
    await _client.putJson(
      '/api/v1/apps/${Uri.encodeComponent(userId)}'
      '/${Uri.encodeComponent(appId)}/banners/${Uri.encodeComponent(bannerId)}',
      body: patch,
    ),
  );

  /// Sends the whole list of ids in the wanted order; the server rejects a set
  /// that is not exactly the app's current banners.
  Future<List<StoreBanner>> reorderBanners(
    String userId,
    String appId,
    List<String> ids,
  ) async {
    final body = await _client.putJson(
      '/api/v1/apps/${Uri.encodeComponent(userId)}'
      '/${Uri.encodeComponent(appId)}/banners/order',
      body: {'ids': ids},
    );
    final raw = body['items'];
    return [
      if (raw is List)
        for (final e in raw)
          if (e is Map<String, dynamic>) StoreBanner.fromJson(e),
    ];
  }

  Future<void> deleteBanner(
    String userId,
    String appId,
    String bannerId,
  ) async {
    await _client.deleteJson(
      '/api/v1/apps/${Uri.encodeComponent(userId)}'
      '/${Uri.encodeComponent(appId)}/banners/${Uri.encodeComponent(bannerId)}',
    );
  }

  /// The store template's older single banner. The server answers `null` when
  /// none is set, which is «no banner», not a failure: anything that is not an
  /// object reads as the empty banner.
  Future<StoreLegacyBanner> legacyBanner(String appId) async {
    final body = await _client.getJsonAny('${_app(appId)}/banner');
    if (body is! Map<String, dynamic>) return const StoreLegacyBanner.empty();
    return StoreLegacyBanner.fromJson(body);
  }

  Future<StoreLegacyBanner> saveLegacyBanner(
    String appId,
    Map<String, dynamic> body,
  ) async => StoreLegacyBanner.fromJson(
    await _client.putJson('${_app(appId)}/banner', body: body),
  );

  // ----------------------------------------------------------- notifications

  Future<Paged<StoreNotification>> notifications(
    String appId, {
    int page = 0,
    int size = 20,
    String family = 'store-admin',
  }) async => _page(
    await _client.getJson(
      '${_base(family, appId)}/notifications?page=$page&size=$size',
    ),
    StoreNotification.fromJson,
    page,
    size,
  );

  Future<StoreSendResult> sendNotification(
    String appId, {
    required String title,
    required String body,
    String family = 'store-admin',
  }) async => StoreSendResult.fromJson(
    await _client.postJson(
      '${_base(family, appId)}/notifications',
      body: {'title': title, 'body': body},
    ),
  );

  // ---------------------------------------------------------------- support

  static String _support(String appId) =>
      '/api/v1/support-admin/${Uri.encodeComponent(appId)}';

  /// Every customer conversation of the app, the one touched last first.
  Future<List<SupportThreadView>> supportThreads(String appId) async {
    final raw = await _client.getJsonAny('${_support(appId)}/threads');
    return <SupportThreadView>[
      if (raw is List)
        for (final e in raw)
          if (e is Map<String, dynamic>) SupportThreadView.fromJson(e),
    ];
  }

  Future<SupportThreadView> supportThread(String appId, String userId) async =>
      SupportThreadView.fromJson(
        await _client.getJson(
          '${_support(appId)}/threads/${Uri.encodeComponent(userId)}',
        ),
      );

  /// The owner's reply. The server stores it as an agent bubble and sends the
  /// whole thread back, so the page shows exactly what was stored.
  Future<SupportThreadView> supportReply(
    String appId,
    String userId,
    String body,
  ) async => SupportThreadView.fromJson(
    await _client.postJson(
      '${_support(appId)}/threads/${Uri.encodeComponent(userId)}/messages',
      body: {'body': body},
    ),
  );

  // ---------------------------------------------------------------- payments

  static String _payments(String userId, String appId) =>
      '/api/v1/payments/settings/${Uri.encodeComponent(userId)}'
      '/apps/${Uri.encodeComponent(appId)}';

  Future<PaymentSettingsView> paymentSettings(
    String userId,
    String appId,
  ) async => PaymentSettingsView.fromJson(
    await _client.getJson(_payments(userId, appId)),
  );

  Future<PaymentSettingsView> savePaymentSettings(
    String userId,
    String appId,
    Map<String, String> values,
  ) async => PaymentSettingsView.fromJson(
    await _client.putJson(_payments(userId, appId), body: values),
  );

  Future<PaymentTestResult> testPaymentSettings(
    String userId,
    String appId,
    Map<String, String> values,
  ) async => PaymentTestResult.fromJson(
    await _client.postJson('${_payments(userId, appId)}/test', body: values),
  );

  Future<void> clearPaymentSettings(String userId, String appId) async {
    await _client.deleteJson(_payments(userId, appId));
  }

  // ------------------------------------------------------------------- media

  /// Uploads one picture and returns the URL that goes into a record.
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
      // The server counts the file against the app when it is told which.
      fields: appId == null ? null : {'appId': appId},
    );
    final url = _str(body['url']);
    if (url.isEmpty) {
      throw const ApiException('رد غير متوقع من السيرفر');
    }
    return url;
  }
}

/// One customer conversation as `support-admin` returns it: the bubbles, and
/// the last one repeated at the top so the inbox list needs no second read.
class SupportThreadView {
  const SupportThreadView({
    required this.userId,
    required this.name,
    required this.messages,
    required this.lastBody,
    required this.lastAt,
    required this.lastSender,
    required this.count,
  });

  final String userId;
  final String name;
  final List<SupportBubble> messages;
  final String lastBody;
  final DateTime? lastAt;
  final String lastSender;
  final int count;

  static SupportThreadView fromJson(Map<String, dynamic> j) {
    final raw = j['messages'];
    return SupportThreadView(
      userId: _str(j['userId']),
      name: _str(j['name']),
      messages: <SupportBubble>[
        if (raw is List)
          for (final e in raw)
            if (e is Map<String, dynamic>) SupportBubble.fromJson(e),
      ],
      lastBody: _str(j['lastBody']),
      lastAt: DateTime.tryParse(_str(j['lastAt'])),
      lastSender: _str(j['lastSender']),
      count: _int(j['count']),
    );
  }
}

/// One support bubble: the customer wrote it, or the agent answered it.
class SupportBubble {
  const SupportBubble({
    required this.sender,
    required this.body,
    required this.at,
  });

  final String sender;
  final String body;
  final DateTime? at;

  bool get fromAgent => sender == 'AGENT';

  static SupportBubble fromJson(Map<String, dynamic> j) => SupportBubble(
    sender: _str(j['sender']),
    body: _str(j['body']),
    at: DateTime.tryParse(_str(j['at'])),
  );
}
