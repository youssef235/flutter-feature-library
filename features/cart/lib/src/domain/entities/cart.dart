/// One customized dish in the cart. Two entries merge when they describe
/// the same dish with the same customization (id + size + extras).
final class CartEntry {
  const CartEntry({
    required this.itemId,
    required this.itemName,
    this.sizeLabel,
    this.extraLabels = const [],
    required this.quantity,
    required this.unitPrice,
  });

  final String itemId;
  final String itemName;
  final String? sizeLabel;
  final List<String> extraLabels;
  final int quantity;
  final double unitPrice;

  double get lineTotal => unitPrice * quantity;

  /// The customization summary line from the design (r5):
  /// "وسط + جبنة زيادة + بيكون".
  String get customizationSummary =>
      [if (sizeLabel != null) sizeLabel!, ...extraLabels].join(' + ');

  bool sameCustomization(CartEntry other) =>
      itemId == other.itemId &&
      sizeLabel == other.sizeLabel &&
      _sameList(extraLabels, other.extraLabels);

  CartEntry withQuantity(int value) => CartEntry(
    itemId: itemId,
    itemName: itemName,
    sizeLabel: sizeLabel,
    extraLabels: extraLabels,
    quantity: value < 1 ? 1 : value,
    unitPrice: unitPrice,
  );

  static bool _sameList(List<String> a, List<String> b) =>
      a.length == b.length &&
      List.generate(a.length, (i) => a[i] == b[i]).every((x) => x);

  @override
  bool operator ==(Object other) =>
      other is CartEntry &&
      other.itemId == itemId &&
      other.sizeLabel == sizeLabel &&
      other.quantity == quantity &&
      other.unitPrice == unitPrice &&
      _sameList(extraLabels, other.extraLabels);

  @override
  int get hashCode =>
      Object.hash(itemId, sizeLabel, quantity, unitPrice, extraLabels.length);
}

/// A validated promo code with its percent off the subtotal.
final class Coupon {
  const Coupon({required this.code, required this.percentOff});

  final String code;
  final int percentOff;

  @override
  bool operator ==(Object other) =>
      other is Coupon && other.code == code && other.percentOff == percentOff;

  @override
  int get hashCode => Object.hash(code, percentOff);
}

/// The money the backend priced for this cart, exactly as it sent it.
/// Null fields mean the backend did not send that number: the screen then
/// shows nothing it cannot source, and never invents a fee.
final class CartTotals {
  const CartTotals({
    this.subtotal,
    this.discount,
    this.deliveryFee,
    this.serviceFee,
    this.total,
  });

  final double? subtotal;
  final double? discount;
  final double? deliveryFee;
  final double? serviceFee;
  final double? total;

  static const CartTotals none = CartTotals();
}

/// The cart plus everything the summary card shows. All totals live here,
/// never in widgets (rule 12).
final class Cart {
  const Cart({
    this.entries = const [],
    this.coupon,
    this.deliveryFee = 0,
    this.serviceFee = 0,
    this.totals = CartTotals.none,
  });

  final List<CartEntry> entries;
  final Coupon? coupon;

  /// What the backend priced. Every getter below prefers it, so the screen
  /// can never show a total the server disagrees with.
  final CartTotals totals;

  /// The chosen delivery city's price, supplied by the host from the app's
  /// delivery cities. Zero when the app has no cities: nothing in the code
  /// prices delivery.
  final double deliveryFee;
  final double serviceFee;

  bool get isEmpty => entries.isEmpty;

  double get subtotal =>
      totals.subtotal ?? entries.fold(0, (sum, entry) => sum + entry.lineTotal);

  double get discount =>
      totals.discount ??
      (coupon == null
          ? 0
          : (subtotal * coupon!.percentOff / 100).roundToDouble());

  /// رسوم الخدمة come from the backend only; the app adds none.
  double get shownServiceFee => totals.serviceFee ?? 0;

  double get shownDeliveryFee => totals.deliveryFee ?? deliveryFee;

  double get total =>
      totals.total ??
      (isEmpty
          ? 0
          : subtotal - discount + shownDeliveryFee + shownServiceFee);
}
