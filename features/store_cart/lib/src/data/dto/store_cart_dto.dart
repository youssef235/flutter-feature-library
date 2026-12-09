import '../../domain/entities/store_cart.dart';

/// DTOs for `/api/v1/store-cart/...` payloads (camelCase on the wire).
final class StoreCartViewDto {
  const StoreCartViewDto(this.view);

  final StoreCartView view;

  factory StoreCartViewDto.fromJson(Map<String, dynamic> json) {
    final entries = (json['entries'] as List<dynamic>? ?? const [])
        .map((e) {
          final m = e as Map<String, dynamic>;
          return StoreCartEntry(
            id: m['id'] as String,
            productId: m['productId'] as String,
            name: m['name'] as String,
            sizeLabel: m['sizeLabel'] as String? ?? '',
            colorLabel: m['colorLabel'] as String? ?? '',
            unitPrice: (m['unitPrice'] as num).toDouble(),
            oldUnitPrice: (m['oldUnitPrice'] as num?)?.toDouble(),
            quantity: m['quantity'] as int,
            iconKey: m['iconKey'] as String?,
            imageUrl: m['imageUrl'] as String?,
          );
        })
        .toList(growable: false);
    return StoreCartViewDto(
      StoreCartView(
        entries: entries,
        subtotal: (json['subtotal'] as num).toDouble(),
        seasonDiscount: (json['seasonDiscount'] as num).toDouble(),
        shippingMethod: ShippingMethod.parse(json['shippingMethod'] as String?),
        shippingCost: (json['shippingCost'] as num).toDouble(),
        total: (json['total'] as num).toDouble(),
        freeShippingThreshold: (json['freeShippingThreshold'] as num? ?? 5000)
            .toDouble(),
        remainingForFreeShipping:
            (json['remainingForFreeShipping'] as num? ?? 0).toDouble(),
        shippingCity: switch (json['shippingCity']) {
          final Map<String, dynamic> m => StoreShippingCity.fromJson(m),
          _ => null,
        },
        needsCity: json['needsCity'] == true,
        shippingLabel: json['shippingLabel'] as String? ?? '',
        couponCode: json['couponCode'] as String? ?? '',
        couponDiscount: (json['couponDiscount'] as num? ?? 0).toDouble(),
      ),
    );
  }
}

final class StoreCheckoutDto {
  const StoreCheckoutDto(this.result);

  final StoreCheckoutResult result;

  factory StoreCheckoutDto.fromJson(Map<String, dynamic> json) =>
      StoreCheckoutDto(
        StoreCheckoutResult(
          orderNumber: json['orderNumber'] as String,
          itemCount: json['itemCount'] as int,
          total: (json['total'] as num).toDouble(),
          shippingMethod: ShippingMethod.parse(
            json['shippingMethod'] as String?,
          ),
          addressLabel: json['addressLabel'] as String,
          paymentLabel: json['paymentLabel'] as String? ?? '',
          shippingCityName: json['shippingCity'] as String? ?? '',
          shippingLabel: json['shippingLabel'] as String? ?? '',
          etaLabel: json['etaLabel'] as String? ?? '',
        ),
      );
}
