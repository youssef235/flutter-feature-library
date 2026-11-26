import '../entities/store_order.dart';

/// Store order history + tracking (the sample store ستايل هب).
abstract interface class StoreOrdersRepository {
  /// The s11 list; [tab] is a StoreOrdersTab wire value ("all" for
  /// everything).
  Future<List<StoreOrder>> orders(String userId, String tab);

  /// The s12 tracking detail.
  Future<StoreOrderDetail> order(String userId, String number);
}

/// Domain failure for the store orders feature; [message] is
/// user-presentable.
final class StoreOrdersException implements Exception {
  const StoreOrdersException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'StoreOrdersException($code): $message';
}
