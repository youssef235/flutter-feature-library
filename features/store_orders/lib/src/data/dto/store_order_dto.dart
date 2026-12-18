import '../../domain/entities/store_order.dart';

/// DTOs for `/api/v1/store-orders/...` payloads (camelCase on the wire).
final class StoreOrderDto {
  const StoreOrderDto(this.order);

  final StoreOrder order;

  factory StoreOrderDto.fromJson(Map<String, dynamic> json) => StoreOrderDto(
    StoreOrder(
      number: json['number'] as String? ?? '',
      status: StoreOrderStatus.parse(json['status'] as String?),
      statusLabel: json['statusLabel'] as String? ?? '',
      badgeStyle: json['badgeStyle'] as String? ?? 'done',
      etaLabel: json['etaLabel'] as String? ?? '',
      itemsSummary: json['itemsSummary'] as String? ?? '',
      itemCount: (json['itemCount'] as num? ?? 0).toInt(),
      total: (json['total'] as num? ?? 0).toDouble(),
      productIds: (json['productIds'] as List<dynamic>? ?? const [])
          .map((e) => e as String)
          .toList(growable: false),
      productImageUrls: (json['productImageUrls'] as List<dynamic>? ?? const [])
          .map((e) => e as String?)
          .toList(growable: false),
      hasPrescription: json['hasPrescription'] == true,
    ),
  );
}

final class StoreOrderListDto {
  const StoreOrderListDto(this.orders);

  final List<StoreOrder> orders;

  factory StoreOrderListDto.fromJson(Map<String, dynamic> json) =>
      StoreOrderListDto(
        (json['orders'] as List<dynamic>? ?? const [])
            .map((e) => StoreOrderDto.fromJson(e as Map<String, dynamic>).order)
            .toList(growable: false),
      );
}

final class StoreOrderDetailDto {
  const StoreOrderDetailDto(this.detail);

  final StoreOrderDetail detail;

  factory StoreOrderDetailDto.fromJson(Map<String, dynamic> json) =>
      StoreOrderDetailDto(
        StoreOrderDetail(
          number: json['number'] as String? ?? '',
          status: StoreOrderStatus.parse(json['status'] as String?),
          statusLabel: json['statusLabel'] as String? ?? '',
          etaLabel: json['etaLabel'] as String? ?? '',
          courier: json['courier'] as String? ?? '',
          trackingNumber: json['trackingNumber'] as String? ?? '',
          lines: (json['lines'] as List<dynamic>? ?? const [])
              .map((e) {
                final m = e as Map<String, dynamic>;
                return StoreOrderLine(
                  productId: m['productId'] as String? ?? '',
                  name: m['name'] as String? ?? '',
                  optionsLabel: m['optionsLabel'] as String? ?? '',
                  quantity: (m['quantity'] as num? ?? 0).toInt(),
                  unitPrice: (m['unitPrice'] as num? ?? 0).toDouble(),
                  iconKey: m['iconKey'] as String?,
                  imageUrl: m['imageUrl'] as String?,
                );
              })
              .toList(growable: false),
          steps: (json['steps'] as List<dynamic>? ?? const [])
              .map((e) {
                final m = e as Map<String, dynamic>;
                return StoreOrderStep(
                  title: m['title'] as String? ?? '',
                  subtitle: m['subtitle'] as String? ?? '',
                  atLabel: m['atLabel'] as String? ?? '',
                  state: StoreOrderStepState.parse(m['state'] as String?),
                );
              })
              .toList(growable: false),
          subtotal: (json['subtotal'] as num? ?? 0).toDouble(),
          seasonDiscount: (json['seasonDiscount'] as num? ?? 0).toDouble(),
          shippingCost: (json['shippingCost'] as num? ?? 0).toDouble(),
          total: (json['total'] as num? ?? 0).toDouble(),
          hasPrescription: json['hasPrescription'] as bool? ?? false,
        ),
      );
}
