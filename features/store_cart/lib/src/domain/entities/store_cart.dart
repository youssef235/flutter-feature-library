/// One line in the store cart (design s6: name, size — color, qty stepper).
final class StoreCartEntry {
  const StoreCartEntry({
    required this.id,
    required this.productId,
    required this.name,
    required this.sizeLabel,
    required this.colorLabel,
    required this.unitPrice,
    this.oldUnitPrice,
    required this.quantity,
    this.iconKey,
    this.imageUrl,
  });

  final String id;
  final String productId;
  final String name;
  final String sizeLabel;
  final String colorLabel;
  final double unitPrice;
  final double? oldUnitPrice;
  final int quantity;
  final String? iconKey;
  final String? imageUrl;

  double get lineTotal => unitPrice * quantity;

  StoreCartEntry copyWith({int? quantity}) => StoreCartEntry(
    id: id,
    productId: productId,
    name: name,
    sizeLabel: sizeLabel,
    colorLabel: colorLabel,
    unitPrice: unitPrice,
    oldUnitPrice: oldUnitPrice,
    quantity: quantity ?? this.quantity,
    iconKey: iconKey,
    imageUrl: imageUrl,
  );
}

/// Delivery options (design s7: أرامكس / Bosta / استلام من الفرع).
enum ShippingMethod {
  aramex('ARAMEX', 'أرامكس', 'من ٢ لـ ٣ أيام', 45),
  bosta('BOSTA', 'Bosta', 'من ١ لـ ٢ يوم', 65),
  pickup('PICKUP', 'استلام من الفرع', 'نفس اليوم', 0);

  const ShippingMethod(this.wire, this.label, this.eta, this.cost);

  final String wire;
  final String label;
  final String eta;
  final double cost;

  static ShippingMethod parse(String? wire) => ShippingMethod.values.firstWhere(
    (m) => m.wire == wire,
    orElse: () => ShippingMethod.aramex,
  );
}

/// The s6 screen model: entries plus the summary block.
final class StoreCartView {
  const StoreCartView({
    required this.entries,
    required this.subtotal,
    required this.seasonDiscount,
    required this.shippingMethod,
    required this.shippingCost,
    required this.total,
    required this.freeShippingThreshold,
    required this.remainingForFreeShipping,
  });

  final List<StoreCartEntry> entries;
  final double subtotal;

  /// خصم تخفيضات الموسم — old price minus current, summed per line.
  final double seasonDiscount;
  final ShippingMethod shippingMethod;
  final double shippingCost;
  final double total;
  final double freeShippingThreshold;
  final double remainingForFreeShipping;

  int get itemCount => entries.fold(0, (sum, e) => sum + e.quantity);
}

/// The s7 confirm outcome.
final class StoreCheckoutResult {
  const StoreCheckoutResult({
    required this.orderNumber,
    required this.itemCount,
    required this.total,
    required this.shippingMethod,
    required this.addressLabel,
    required this.paymentLabel,
  });

  final String orderNumber;
  final int itemCount;
  final double total;
  final ShippingMethod shippingMethod;
  final String addressLabel;
  final String paymentLabel;
}
