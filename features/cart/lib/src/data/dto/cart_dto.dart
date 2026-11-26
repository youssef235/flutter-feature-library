import '../../domain/entities/cart.dart';

/// Wire shapes of `/api/v1/cart/{userId}`, mirrored field-for-field with
/// the backend's CartResponse (camelCase).
final class CartDto {
  const CartDto._(this.entries, this.coupon);

  final List<CartEntry> entries;
  final Coupon? coupon;

  factory CartDto.fromJson(Map<String, dynamic> json) {
    final coupon = json['coupon'] as Map<String, dynamic>?;
    return CartDto._(
      [
        for (final e in json['entries'] as List<dynamic>)
          _entry(e as Map<String, dynamic>),
      ],
      coupon == null
          ? null
          : Coupon(
              code: coupon['code'] as String,
              percentOff: coupon['percentOff'] as int),
    );
  }

  static CartEntry _entry(Map<String, dynamic> json) => CartEntry(
        itemId: json['itemId'] as String,
        itemName: json['itemName'] as String,
        sizeLabel: json['sizeLabel'] as String?,
        extraLabels:
            (json['extraLabels'] as List<dynamic>? ?? const []).cast<String>(),
        quantity: json['quantity'] as int,
        unitPrice: (json['unitPrice'] as num).toDouble(),
      );

  static Map<String, dynamic> entryToJson(CartEntry entry) => {
        'itemId': entry.itemId,
        'itemName': entry.itemName,
        'sizeLabel': entry.sizeLabel,
        'extraLabels': entry.extraLabels,
        'quantity': entry.quantity,
        'unitPrice': entry.unitPrice,
      };
}
