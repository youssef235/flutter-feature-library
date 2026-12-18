/// One store order card (design s11).
final class StoreOrder {
  const StoreOrder({
    required this.number,
    required this.status,
    required this.statusLabel,
    required this.badgeStyle,
    required this.etaLabel,
    required this.itemsSummary,
    required this.itemCount,
    required this.total,
    required this.productIds,
    this.productImageUrls = const [],
    this.hasPrescription = false,
  });

  /// e.g. "SO-2841".
  final String number;
  final StoreOrderStatus status;

  /// "في الطريق" / "قيد التحضير" / "اتسلم" / "ملغية".
  final String statusLabel;

  /// Badge color family: "way" / "prep" / "done".
  final String badgeStyle;

  /// "النهاردة — التوصيل المتوقع ٢٨ نوفمبر".
  final String etaLabel;

  /// "٤ منتجات" / "٢ منتج" / "منتج واحد".
  final String itemsSummary;
  final int itemCount;
  final double total;
  final List<String> productIds;

  /// Optional image per product, same order as [productIds] (null = none).
  final List<String?> productImageUrls;

  /// True when the customer already sent a prescription photo with this
  /// order. The server sends a flag, never a URL: the image is bytes behind
  /// an authenticated route.
  final bool hasPrescription;
}

enum StoreOrderStatus {
  onTheWay('ON_THE_WAY'),
  preparing('PREPARING'),
  delivered('DELIVERED'),
  canceled('CANCELED');

  const StoreOrderStatus(this.wire);

  final String wire;

  static StoreOrderStatus parse(String? wire) =>
      StoreOrderStatus.values.firstWhere(
        (s) => s.wire == wire,
        orElse: () => StoreOrderStatus.onTheWay,
      );
}

/// The s11 tabs, in the design's order.
enum StoreOrdersTab {
  all('all', 'الكل'),
  preparing('preparing', 'قيد التحضير'),
  // An order whose card checkout is still open after the window: the server
  // keeps it PREPARING and parks it here instead of the active list.
  awaitingPayment('awaiting_payment', 'بانتظار الدفع'),
  onTheWay('on_the_way', 'قيد التوصيل'),
  delivered('delivered', 'اتسلمت'),
  canceled('canceled', 'ملغية');

  const StoreOrdersTab(this.wire, this.arabicLabel);

  final String wire;
  final String arabicLabel;
}

/// One product line inside the tracking detail (design s12).
final class StoreOrderLine {
  const StoreOrderLine({
    required this.productId,
    required this.name,
    required this.optionsLabel,
    required this.quantity,
    required this.unitPrice,
    this.iconKey,
    this.imageUrl,
  });

  final String productId;
  final String name;
  final String? iconKey;
  final String? imageUrl;

  /// "مقاس ٤٢ — بنفسجي".
  final String optionsLabel;
  final int quantity;
  final double unitPrice;

  /// The design shows the line total (unit × qty).
  double get lineTotal => unitPrice * quantity;
}

/// One timeline step (design s12).
final class StoreOrderStep {
  const StoreOrderStep({
    required this.title,
    required this.subtitle,
    required this.atLabel,
    required this.state,
  });

  final String title;
  final String subtitle;
  final String atLabel;
  final StoreOrderStepState state;
}

enum StoreOrderStepState {
  done('DONE'),
  current('CURRENT'),
  pending('PENDING');

  const StoreOrderStepState(this.wire);

  final String wire;

  static StoreOrderStepState parse(String? wire) =>
      StoreOrderStepState.values.firstWhere(
        (s) => s.wire == wire,
        orElse: () => StoreOrderStepState.pending,
      );
}

/// The s12 tracking detail.
final class StoreOrderDetail {
  const StoreOrderDetail({
    required this.number,
    required this.status,
    required this.statusLabel,
    required this.etaLabel,
    required this.courier,
    required this.trackingNumber,
    required this.lines,
    required this.steps,
    required this.subtotal,
    required this.seasonDiscount,
    required this.shippingCost,
    required this.total,
    this.hasPrescription = false,
  });

  final String number;
  final StoreOrderStatus status;
  final String statusLabel;
  final String etaLabel;

  /// "أرامكس".
  final String courier;

  /// "٤٤٧٨٢١٩٣٠".
  final String trackingNumber;
  final List<StoreOrderLine> lines;
  final List<StoreOrderStep> steps;
  final double subtotal;
  final double seasonDiscount;
  final double shippingCost;
  final double total;

  /// Whether the customer attached a prescription photo to this order.
  /// The bytes stay on the server; this only says one is there.
  final bool hasPrescription;
}
