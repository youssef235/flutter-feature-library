import '../../domain/entities/store_product.dart';
import '../../domain/entities/store_review.dart';
import '../../domain/repositories/store_catalog_repository.dart';

/// Offline store catalog seeded with the design's exact products (s1-s4:
/// ستايل هب). Mirrors the backend the backend seeder.
final class FakeStoreCatalogRepository implements StoreCatalogRepository {
  static const List<StoreCategory> sampleCategories = [
    StoreCategory(
      id: 'scat-shoes',
      iconKey: 'shoes',
      name: 'أحذية',
      subtitle: 'سنيكرز، رياضي، كلاسيك',
      productCount: 124,
    ),
    StoreCategory(
      id: 'scat-clothes',
      iconKey: 'clothes',
      name: 'ملابس رجالي',
      subtitle: 'تيشيرتات، قمصان، بناطيل',
      productCount: 310,
    ),
    StoreCategory(
      id: 'scat-accessories',
      iconKey: 'watch',
      name: 'إكسسوارات',
      subtitle: 'ساعات، نظارات، أحزمة',
      productCount: 86,
    ),
    StoreCategory(
      id: 'scat-bags',
      iconKey: 'bag',
      name: 'شنط',
      subtitle: 'يد، ظهر، كروس',
      productCount: 54,
    ),
    StoreCategory(
      id: 'scat-electronics',
      iconKey: 'headphones',
      name: 'إلكترونيات',
      subtitle: 'سماعات، شواحن، ساعات ذكية',
      productCount: 97,
    ),
    StoreCategory(
      id: 'scat-mobiles',
      iconKey: 'phone',
      name: 'موبايلات',
      subtitle: 'أحدث الموديلات والإكسسوار',
      productCount: 42,
    ),
  ];

  static const List<StoreProduct> sampleProducts = [
    StoreProduct(
      id: 'sp-air-runner',
      categoryId: 'scat-shoes',
      iconKey: 'shoes',
      name: 'سنيكرز إير رانر',
      brand: 'نايك سبورت',
      description:
          'خامة ميش تسمح بالتهوية، نعل فوم مريح للمشي الطويل، ووزن خفيف '
          '٢٦٠ جرام بس. مثالي للجري والاستخدام اليومي. ضمان سنة ضد عيوب '
          'الصناعة وإرجاع مجاني خلال ١٤ يوم.',
      price: 1499,
      oldPrice: 2200,
      discountPercent: 32,
      rating: 4.7,
      ratingCount: 1240,
      soldCount: 320,
      sizes: ['٤٠', '٤١', '٤٢', '٤٣', '٤٤', '٤٥'],
      colors: ['بنفسجي ليلي'],
    ),
    StoreProduct(
      id: 'sp-cloud-walk',
      categoryId: 'scat-shoes',
      iconKey: 'shoes',
      name: 'سنيكرز كلود ووك',
      brand: 'نايك سبورت',
      description: 'نعل سحابي مريح طول اليوم.',
      price: 1899,
      rating: 4.5,
      ratingCount: 640,
      soldCount: 210,
      isNew: true,
      sizes: ['٤٠', '٤١', '٤٢', '٤٣'],
      colors: ['أبيض'],
    ),
    StoreProduct(
      id: 'sp-night-vapor',
      categoryId: 'scat-shoes',
      iconKey: 'shoes',
      name: 'سنيكرز نايت فيبر',
      brand: 'نايك سبورت',
      description: 'خفيف وانسيابي للجري الليلي.',
      price: 2499,
      rating: 4.9,
      ratingCount: 980,
      soldCount: 180,
      sizes: ['٤١', '٤٢', '٤٣', '٤٤'],
      colors: ['أسود'],
    ),
    StoreProduct(
      id: 'sp-classic-leather',
      categoryId: 'scat-shoes',
      iconKey: 'shoes',
      name: 'حذاء كلاسيك جلد',
      brand: 'كلاسيك',
      description: 'جلد طبيعي بخياطة يدوية.',
      price: 1199,
      oldPrice: 1600,
      discountPercent: 25,
      rating: 4.4,
      ratingCount: 420,
      soldCount: 95,
      sizes: ['٤٠', '٤١', '٤٢', '٤٣', '٤٤'],
      colors: ['بني'],
    ),
    StoreProduct(
      id: 'sp-trail-pro',
      categoryId: 'scat-shoes',
      iconKey: 'shoes',
      name: 'سنيكرز تريل برو',
      brand: 'تريل',
      description: 'مصمم للطرق الوعرة والمشي الطويل.',
      price: 2999,
      rating: 4.8,
      ratingCount: 510,
      soldCount: 140,
      sizes: ['٤٢', '٤٣', '٤٤', '٤٥'],
      colors: ['رمادي'],
    ),
    StoreProduct(
      id: 'sp-flex-runner',
      categoryId: 'scat-shoes',
      iconKey: 'shoes',
      name: 'حذاء رياضي فليكس',
      brand: 'فليكس',
      description: 'رياضي خفيف للاستخدام اليومي.',
      price: 999,
      rating: 4.3,
      ratingCount: 260,
      soldCount: 410,
      sizes: ['٤٠', '٤١', '٤٢'],
      colors: ['أزرق'],
    ),
    StoreProduct(
      id: 'sp-oversize-tee',
      categoryId: 'scat-clothes',
      iconKey: 'clothes',
      name: 'تيشيرت أوفرسايز',
      brand: 'ستايل هب',
      description: 'قطن ١٠٠٪ بقصة واسعة.',
      price: 350,
      oldPrice: 500,
      discountPercent: 30,
      rating: 4.5,
      ratingCount: 830,
      soldCount: 620,
      sizes: ['M', 'L', 'XL'],
      colors: ['أسود', 'أبيض'],
    ),
    StoreProduct(
      id: 'sp-luna-watch',
      categoryId: 'scat-accessories',
      iconKey: 'watch',
      name: 'ساعة لونا كلاسيك',
      brand: 'لونا',
      description: 'ساعة أنيقة بسوار جلد.',
      price: 2899,
      rating: 4.9,
      ratingCount: 350,
      soldCount: 75,
      isNew: true,
      colors: ['بني', 'أسود'],
    ),
    StoreProduct(
      id: 'sp-pro-light-buds',
      categoryId: 'scat-electronics',
      iconKey: 'headphones',
      name: 'سماعة برو لايت',
      brand: 'برو',
      description: 'عزل ضوضاء وبطارية ٣٠ ساعة.',
      price: 1999,
      rating: 4.8,
      ratingCount: 1120,
      soldCount: 260,
      isNew: true,
      colors: ['أبيض'],
    ),
  ];

  @override
  Future<StoreHome> home() async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final flash =
        sampleProducts.where((p) => p.discountPercent != null).toList()
          ..sort((a, b) => b.soldCount.compareTo(a.soldCount));
    return StoreHome(
      storeName: 'ستايل هب',
      categories: sampleCategories,
      // The design's home flash row shows the two hottest discounted cards.
      flashProducts: flash.take(2).toList(growable: false),
      flashEndsAt: DateTime.now().add(const Duration(hours: 5)),
      newProducts: sampleProducts.where((p) => p.isNew).toList(growable: false),
    );
  }

  @override
  Future<List<StoreProduct>> allProducts(StoreSort sort) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return sortProducts([...sampleProducts], sort);
  }

  @override
  Future<List<StoreProduct>> products(String categoryId, StoreSort sort) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (sampleCategories.every((c) => c.id != categoryId)) {
      throw const StoreCatalogException(
        'category_not_found',
        'هذا القسم غير موجود',
      );
    }
    final list = sampleProducts
        .where((p) => p.categoryId == categoryId)
        .toList();
    switch (sort) {
      case StoreSort.bestSelling:
        list.sort((a, b) => b.soldCount.compareTo(a.soldCount));
      case StoreSort.priceDesc:
        list.sort((a, b) => b.price.compareTo(a.price));
      case StoreSort.newest:
        list.sort((a, b) {
          final byNew = (b.isNew ? 1 : 0).compareTo(a.isNew ? 1 : 0);
          return byNew != 0 ? byNew : b.soldCount.compareTo(a.soldCount);
        });
    }
    return List.unmodifiable(list);
  }

  /// Per-call delays for [search], consumed in order, so a test can make an
  /// early query answer after a later one. Empty means every call waits the
  /// usual 50ms.
  final List<int> searchDelaysMs = [];

  @override
  Future<List<StoreProduct>> search(String query, StoreSort sort) async {
    final delay = searchDelaysMs.isEmpty ? 50 : searchDelaysMs.removeAt(0);
    await Future<void>.delayed(Duration(milliseconds: delay));
    final needle = query.trim();
    if (needle.isEmpty) return const [];
    final list = sampleProducts
        .where((p) => p.name.contains(needle) || p.brand.contains(needle))
        .toList();
    switch (sort) {
      case StoreSort.bestSelling:
        list.sort((a, b) => b.soldCount.compareTo(a.soldCount));
      case StoreSort.priceDesc:
        list.sort((a, b) => b.price.compareTo(a.price));
      case StoreSort.newest:
        list.sort((a, b) {
          final byNew = (b.isNew ? 1 : 0).compareTo(a.isNew ? 1 : 0);
          return byNew != 0 ? byNew : b.soldCount.compareTo(a.soldCount);
        });
    }
    return List.unmodifiable(list);
  }

  @override
  Future<StoreProduct> product(String productId) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    return sampleProducts.firstWhere(
      (p) => p.id == productId,
      orElse: () => throw const StoreCatalogException(
        'product_not_found',
        'هذا المنتج غير موجود',
      ),
    );
  }

  /// The design s13's three review cards on the air-runner.
  static const List<StoreReview> _sampleReviews = [
    StoreReview(
      id: 'sr-1',
      author: 'محمد سامي',
      sizeLabel: '٤٢',
      stars: 5,
      text:
          'الخامة ممتازة والمقاس مظبوط بالضبط. الشحن وصل قبل المعاد '
          'بيوم. تجربة شراء سلسة جدًا.',
      helpfulCount: 12,
      hasPhoto: true,
      ago: 'منذ يومين',
      storeReply: 'شكراً يا محمد، نورتنا. لو محتاج مقاس تاني إحنا تحت أمرك.',
    ),
    StoreReview(
      id: 'sr-2',
      author: 'سارة أحمد',
      sizeLabel: '٤١',
      stars: 4,
      text:
          'شكلهم أحلى من الصور بجد. نجمة ناقصة بس عشان العلبة وصلت '
          'مضغوطة شوية، بس المنتج نفسه سليم.',
      helpfulCount: 8,
      hasPhoto: false,
      ago: 'منذ أسبوع',
      storeReply: 'شكراً يا سارة، وآسفين على العلبة. اتكلمنا مع شركة الشحن.',
    ),
    StoreReview(
      id: 'sr-3',
      author: 'عمر خالد',
      sizeLabel: '٤٣',
      stars: 5,
      text:
          'تالت مرة أشتري من نفس الماركة. الجلد ناعم والخياطة نضيفة. '
          'يستاهل السعر.',
      helpfulCount: 5,
      hasPhoto: false,
      ago: 'منذ أسبوعين',
      storeReply: 'شكراً يا عمر، نورتنا تاني.',
    ),
  ];

  @override
  Future<StoreReviewSummary> reviewSummary(String productId) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final product = await this.product(productId);
    final written = await reviews(productId);
    if (written.isEmpty) {
      return StoreReviewSummary(
        productId: product.id,
        average: product.rating,
        count: 0,
        distribution: const {5: 0, 4: 0, 3: 0, 2: 0, 1: 0},
      );
    }
    // Mirrors the backend: the summary aggregates the written reviews.
    final distribution = <int, double>{
      for (var star = 5; star >= 1; star--)
        star: written.where((r) => r.stars == star).length / written.length,
    };
    final average =
        written.map((r) => r.stars).reduce((a, b) => a + b) / written.length;
    return StoreReviewSummary(
      productId: product.id,
      average: (average * 10).round() / 10,
      count: written.length,
      distribution: distribution,
    );
  }

  @override
  Future<StoreReview> submitReview(
    String productId, {
    required int stars,
    required String text,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await product(productId); // 404 on unknown products, like the backend
    if (stars < 1 || stars > 5) {
      throw const StoreCatalogException('invalid_rating', 'تقييم غير صالح');
    }
    return StoreReview(
      id: 'rv-written',
      author: 'أنت',
      sizeLabel: '',
      stars: stars,
      text: text,
      helpfulCount: 0,
      hasPhoto: false,
      ago: 'الآن',
    );
  }

  @override
  Future<List<StoreReview>> reviews(
    String productId, {
    String filter = 'newest',
    String? sizeLabel,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    await product(productId); // 404 on unknown products, like the backend
    if (productId != 'sp-air-runner') return const [];
    var list = _sampleReviews.where(
      (r) => sizeLabel == null || sizeLabel.isEmpty || r.sizeLabel == sizeLabel,
    );
    if (filter == 'with_photos') list = list.where((r) => r.hasPhoto);
    final sorted = list.toList();
    if (filter == 'top') {
      sorted.sort((a, b) => b.stars.compareTo(a.stars));
    } else {
      sorted.sort((a, b) => b.id.compareTo(a.id)); // الأحدث
    }
    return List.unmodifiable(sorted);
  }
}
