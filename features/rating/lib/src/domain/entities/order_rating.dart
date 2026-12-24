/// The rating context the host hands the feature: which delivered order
/// is being rated (design r13 shows "طلب #١٠٣٩ — اتسلّم أمس ٨:٤٠ م").
final class RatingContext {
  const RatingContext({
    required this.orderId,
    required this.restaurantName,
    required this.orderNumberLabel,
    required this.deliveredLabel,
    this.courierName,
    this.deliveryMinutes,
  });

  final int orderId;
  final String restaurantName;

  /// "#١٠٣٩" — preformatted by the caller.
  final String orderNumberLabel;

  /// "اتسلّم أمس ٨:٤٠ م".
  final String deliveredLabel;

  /// Courier card data; absent means no courier section.
  final String? courierName;
  final int? deliveryMinutes;

  @override
  bool operator ==(Object other) =>
      other is RatingContext &&
      other.orderId == orderId &&
      other.restaurantName == restaurantName;

  @override
  int get hashCode => Object.hash(orderId, restaurantName);
}

/// A submitted rating. The tip is recorded intent; charging lands with
/// the payments feature, never here.
final class OrderRating {
  const OrderRating({
    required this.orderId,
    required this.foodRating,
    this.tags = const [],
    this.note,
    required this.courierRating,
    this.tipAmount = 0,
  });

  final int orderId;
  final int foodRating;
  final List<String> tags;
  final String? note;
  final int courierRating;
  final double tipAmount;

  /// The quick-tag catalog from design r13; the backend enforces the
  /// same list.
  ///
  /// These are the words a rating stores, so they stay as they are whatever
  /// language the app speaks. The chip's word on screen comes from
  /// `RatingStrings.tag`, which maps each stored word to the app's own.
  static const List<String> allowedTags = [
    'الأكل طازج',
    'وصل ساخن',
    'التغليف ممتاز',
    'الكمية كافية',
    'الصوص حلو',
  ];

  /// Tip presets from the design: ٥ / ١٠ / ١٥ ج.
  static const List<double> tipPresets = [5, 10, 15];

  @override
  bool operator ==(Object other) =>
      other is OrderRating &&
      other.orderId == orderId &&
      other.foodRating == foodRating &&
      other.courierRating == courierRating &&
      other.tipAmount == tipAmount;

  @override
  int get hashCode =>
      Object.hash(orderId, foodRating, courierRating, tipAmount);
}
