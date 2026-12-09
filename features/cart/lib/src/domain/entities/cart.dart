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

/// The cart plus everything the summary card shows. All totals live here,
/// never in widgets (rule 12).
final class Cart {
  const Cart({
    this.entries = const [],
    this.coupon,
    this.deliveryFee = 0,
    this.serviceFee = 5,
  });

  final List<CartEntry> entries;
  final Coupon? coupon;

  /// The chosen delivery city's price, supplied by the host from the app's
  /// delivery cities. Zero when the app has no cities: nothing in the code
  /// prices delivery.
  final double deliveryFee;
  final double serviceFee;

  bool get isEmpty => entries.isEmpty;

  double get subtotal => entries.fold(0, (sum, entry) => sum + entry.lineTotal);

  double get discount => coupon == null
      ? 0
      : (subtotal * coupon!.percentOff / 100).roundToDouble();

  double get total =>
      isEmpty ? 0 : subtotal - discount + deliveryFee + serviceFee;
}
