import '../../store_cart_strings.dart';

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

/// How the order reaches the customer. The server names two: delivery to an
/// address it charges for by city, and pickup from the branch, which it
/// charges nothing for. The price is never decided here.
enum ShippingMethod {
  delivery('DELIVERY'),
  pickup('PICKUP');

  const ShippingMethod(this.wire);

  final String wire;

  /// The words the order screens show, in the app's own language. They were
  /// written here in Arabic, so an English app's confirmation still read
  /// «توصيل» and «من ٢ لـ ٣ أيام».
  String get label => this == pickup
      ? StoreCartStrings.forAppLanguage.shipPickup
      : StoreCartStrings.forAppLanguage.shipDelivery;

  String get eta => this == pickup
      ? StoreCartStrings.forAppLanguage.shipPickupEta
      : StoreCartStrings.forAppLanguage.shipDeliveryEta;

  /// Anything that is not pickup is a delivery: the older spellings the
  /// server used (ARAMEX, BOSTA) all meant a courier to the door.
  static ShippingMethod parse(String? wire) =>
      wire?.trim().toUpperCase() == 'PICKUP' ? pickup : delivery;
}

/// One city the owner delivers to, as the customer's app reads it:
/// `GET /api/v1/store-shipping/cities`.
final class StoreShippingCity {
  const StoreShippingCity({
    required this.id,
    required this.name,
    required this.price,
  });

  final String id;
  final String name;

  /// What delivery costs in this city, in pounds. The server's number.
  final double price;

  static StoreShippingCity fromJson(Map<String, dynamic> j) => StoreShippingCity(
    id: '${j['id'] ?? ''}',
    name: '${j['name'] ?? ''}',
    price: (j['price'] as num? ?? 0).toDouble(),
  );
}

/// One address the customer saved for delivery, as the server holds it:
/// `GET /api/v1/addresses/{userId}`.
final class StoreAddress {
  const StoreAddress({
    required this.id,
    required this.label,
    required this.details,
    this.phone = '',
    this.cityId = '',
    this.cityName = '',
  });

  final String id;

  /// «المنزل» / «الشغل» — the name the customer gave it.
  final String label;

  /// The street line the courier reads.
  final String details;

  /// The number the courier calls. Empty on an address saved before the
  /// checkout asked for one; the order is useless without it, so the dialog
  /// asks now.
  final String phone;

  /// The city this address sits in; empty when it was saved before cities.
  final String cityId;
  final String cityName;

  /// `المنزل — ١٢ شارع التحرير` for a picker row.
  String get line => details.isEmpty ? label : '$label — $details';

  static StoreAddress fromJson(Map<String, dynamic> j) => StoreAddress(
    id: '${j['id'] ?? ''}',
    label: '${j['label'] ?? ''}',
    details: '${j['details'] ?? ''}',
    phone: '${j['phone'] ?? ''}',
    cityId: '${j['cityId'] ?? ''}',
    cityName: '${j['cityName'] ?? ''}',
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
    this.shippingCity,
    this.needsCity = false,
    this.shippingLabel = '',
    this.couponCode = '',
    this.couponDiscount = 0,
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

  /// The city the price was quoted for; null when the customer has not picked
  /// one yet, and then [needsCity] is true and delivery has no price.
  final StoreShippingCity? shippingCity;

  /// The server's answer: delivery cannot be priced until a city is chosen.
  final bool needsCity;

  /// The server's own words for the method: «توصيل» or «استلام من الفرع».
  final String shippingLabel;

  /// The coupon the server accepted for this cart, empty when none is applied.
  final String couponCode;

  /// What the accepted coupon took off, before shipping. The server computes
  /// it; the client never does.
  final double couponDiscount;

  int get itemCount => entries.fold(0, (sum, e) => sum + e.quantity);

  /// Whether delivery has a price to show. A delivery cart with no city
  /// chosen has none: [shippingCost] is 0 because the server could not price
  /// it, not because delivery is free, and [total] is the subtotal without
  /// delivery. The screens say «هيتحدد بعد اختيار المدينة» instead of
  /// printing «مجاني» and a total nobody can pay. Once the order is over the
  /// free-shipping threshold delivery costs nothing whatever the city, so the
  /// figure is real and the total stands.
  bool get shippingPriced => !needsCity || remainingForFreeShipping <= 0;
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
    this.shippingCityName = '',
    this.shippingLabel = '',
    this.etaLabel = '',
  });

  final String orderNumber;
  final int itemCount;
  final double total;
  final ShippingMethod shippingMethod;
  final String addressLabel;
  final String paymentLabel;

  /// The city the order was charged for, as the server names it.
  final String shippingCityName;

  /// «توصيل» / «استلام من الفرع», from the server.
  final String shippingLabel;

  /// The delivery estimate the server sent with the order.
  final String etaLabel;
}
