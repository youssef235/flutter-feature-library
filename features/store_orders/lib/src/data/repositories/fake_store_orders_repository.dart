import '../../domain/entities/store_order.dart';
import '../../domain/repositories/store_orders_repository.dart';

/// Offline store orders seeded with the designs s11/s12 sample data — the
/// same four orders the backend's the backend seeder serves.
final class FakeStoreOrdersRepository implements StoreOrdersRepository {

  /// Order numbers whose prescription photo was uploaded in this session.
  final Set<String> _withPrescription = <String>{};

  /// Whether [number] carries a photo, for a test to assert on.
  bool hasPrescription(String number) => _withPrescription.contains(number);
  final List<StoreOrder> _orders = const [
    StoreOrder(
      number: 'SO-2841',
      status: StoreOrderStatus.onTheWay,
      statusLabel: 'في الطريق',
      badgeStyle: 'way',
      etaLabel: 'النهاردة — التوصيل المتوقع ٢٨ نوفمبر',
      itemsSummary: '٤ منتجات',
      itemCount: 4,
      total: 4292,
      productIds: ['sp-air-runner', 'sp-oversize-tee', 'sp-luna-watch'],
    ),
    StoreOrder(
      number: 'SO-2793',
      status: StoreOrderStatus.preparing,
      statusLabel: 'قيد التحضير',
      badgeStyle: 'prep',
      etaLabel: 'أمبارح — ٢ منتج',
      itemsSummary: '٢ منتج',
      itemCount: 2,
      total: 1150,
      productIds: ['sp-flex-runner', 'sp-oversize-tee'],
    ),
    StoreOrder(
      number: 'SO-2650',
      status: StoreOrderStatus.delivered,
      statusLabel: 'اتسلم',
      badgeStyle: 'done',
      etaLabel: 'اتسلم ١٢ نوفمبر — ٣ منتجات',
      itemsSummary: '٣ منتجات',
      itemCount: 3,
      total: 3248,
      productIds: ['sp-cloud-walk', 'sp-pro-light-buds', 'sp-oversize-tee'],
    ),
    StoreOrder(
      number: 'SO-2412',
      status: StoreOrderStatus.delivered,
      statusLabel: 'اتسلم',
      badgeStyle: 'done',
      etaLabel: 'اتسلم ٢٨ أكتوبر — منتج واحد',
      itemsSummary: 'منتج واحد',
      itemCount: 1,
      total: 499,
      productIds: ['sp-flex-runner'],
    ),
  ];

  static const StoreOrderDetail _tracked = StoreOrderDetail(
    number: 'SO-2841',
    status: StoreOrderStatus.onTheWay,
    statusLabel: 'في الطريق',
    etaLabel: 'التوصيل ٢٨ نوفمبر',
    courier: 'أرامكس',
    trackingNumber: '٤٤٧٨٢١٩٣٠',
    lines: [
      StoreOrderLine(
        productId: 'sp-air-runner',
        name: 'سنيكرز إير رانر',
        optionsLabel: 'مقاس ٤٢ — بنفسجي',
        quantity: 1,
        unitPrice: 1499,
      ),
      StoreOrderLine(
        productId: 'sp-oversize-tee',
        name: 'تيشيرت أوفرسايز',
        optionsLabel: 'مقاس L — أسود',
        quantity: 2,
        unitPrice: 350,
      ),
      StoreOrderLine(
        productId: 'sp-luna-watch',
        name: 'ساعة لونا كلاسيك',
        optionsLabel: 'فضي — جلد',
        quantity: 1,
        unitPrice: 2899,
      ),
    ],
    steps: [
      StoreOrderStep(
        title: 'اتأكد الطلب',
        subtitle: '',
        atLabel: 'النهاردة ١٠:٢٤ ص',
        state: StoreOrderStepState.done,
      ),
      StoreOrderStep(
        title: 'اتجهز واتسلم للشحن',
        subtitle: '',
        atLabel: 'النهاردة ٢:١٠ م',
        state: StoreOrderStepState.done,
      ),
      StoreOrderStep(
        title: 'في الطريق إليك',
        subtitle: 'وصل مركز توزيع القاهرة',
        atLabel: '٦:٤٥ م',
        state: StoreOrderStepState.current,
      ),
      StoreOrderStep(
        title: 'خرج للتوصيل',
        subtitle: 'المندوب هيتصل بيك قبل الوصول',
        atLabel: '',
        state: StoreOrderStepState.pending,
      ),
      StoreOrderStep(
        title: 'اتسلم',
        subtitle: 'متوقع ٢٨ نوفمبر',
        atLabel: '',
        state: StoreOrderStepState.pending,
      ),
    ],
    subtotal: 5098,
    seasonDiscount: 851,
    shippingCost: 45,
    total: 4292,
  );

  @override
  Future<List<StoreOrder>> orders(String userId, String tab) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    bool matches(StoreOrder o) => switch (tab) {
      'preparing' => o.status == StoreOrderStatus.preparing,
      'on_the_way' => o.status == StoreOrderStatus.onTheWay,
      'delivered' => o.status == StoreOrderStatus.delivered,
      'canceled' => o.status == StoreOrderStatus.canceled,
      _ => true,
    };
    return _orders.where(matches).toList(growable: false);
  }

  @override
  Future<StoreOrderDetail> order(String userId, String number) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    if (number == _tracked.number) {
      final t = _tracked;
      return StoreOrderDetail(
        number: t.number,
        status: t.status,
        statusLabel: t.statusLabel,
        etaLabel: t.etaLabel,
        courier: t.courier,
        trackingNumber: t.trackingNumber,
        lines: t.lines,
        steps: t.steps,
        subtotal: t.subtotal,
        seasonDiscount: t.seasonDiscount,
        shippingCost: t.shippingCost,
        total: t.total,
        hasPrescription: _withPrescription.contains(number),
      );
    }
    if (_orders.any((o) => o.number == number)) {
      // A delivered order has no live timeline; serve a minimal detail.
      final card = _orders.firstWhere((o) => o.number == number);
      return StoreOrderDetail(
        number: card.number,
        status: card.status,
        statusLabel: card.statusLabel,
        etaLabel: card.etaLabel,
        courier: '',
        trackingNumber: '',
        lines: const [],
        steps: const [],
        subtotal: card.total,
        seasonDiscount: 0,
        shippingCost: 0,
        total: card.total,
        hasPrescription: _withPrescription.contains(card.number),
      );
    }
    throw const StoreOrdersException('not_found', 'الطلب ده مش موجود');
  }

  @override
  Future<void> attachPrescription(
    String userId,
    String number, {
    required List<int> bytes,
    required String contentType,
  }) async {
    if (bytes.isEmpty) {
      throw const StoreOrdersException('invalid', 'صورة الروشتة فاضية.');
    }
    _withPrescription.add(number);
  }
}
