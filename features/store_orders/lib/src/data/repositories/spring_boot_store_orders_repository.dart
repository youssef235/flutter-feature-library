import 'package:app_core/app_core.dart';

import '../../domain/entities/store_order.dart';
import '../../domain/repositories/store_orders_repository.dart';
import '../dto/store_order_dto.dart';

/// Store orders repository against the platform backend
/// (`/api/v1/store-orders/...`).
final class SpringBootStoreOrdersRepository implements StoreOrdersRepository {
  const SpringBootStoreOrdersRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  /// A slow or dead connection is a state the screen shows, not a spinner
  /// that never ends.
  static const Duration _timeout = Duration(seconds: 25);

  static const StoreOrdersException _unreachable = StoreOrdersException(
    'unreachable',
    'مش قادرين نحمّل طلباتك دلوقتي. اتأكد من النت وجرّب تاني.',
  );

  StoreOrdersException _failure(ApiException e) => switch (e.statusCode) {
    404 => const StoreOrdersException('not_found', 'الطلب ده مش موجود'),
    400 || 422 => StoreOrdersException('invalid', e.message),
    _ => StoreOrdersException('server', e.message),
  };

  /// Runs one call and turns every failure into a [StoreOrdersException]: a
  /// network error or a timeout is not an ApiException, and it used to escape
  /// the cubit and leave the screen loading forever.
  Future<T> _call<T>(Future<T> Function() run) async {
    try {
      return await run().timeout(_timeout);
    } on ApiException catch (e) {
      throw _failure(e);
    } on StoreOrdersException {
      rethrow;
    } catch (_) {
      throw _unreachable;
    }
  }

  @override
  Future<List<StoreOrder>> orders(String userId, String tab) => _call(() async {
    final json = await _apiClient.getJson(
      'store-orders/${Uri.encodeComponent(userId)}?tab=$tab',
    );
    return StoreOrderListDto.fromJson(json).orders;
  });

  @override
  Future<void> attachPrescription(
    String userId,
    String number, {
    required List<int> bytes,
    required String contentType,
  }) => _call(() async {
    if (_apiClient is! MultipartApiClient) {
      throw const StoreOrdersException(
        'upload_unsupported',
        'مش قادرين نرفع الصورة من النسخة دي.',
      );
    }
    final uploader = _apiClient as MultipartApiClient;
    await uploader.postMultipart(
      'store-orders/${Uri.encodeComponent(userId)}'
      '/${Uri.encodeComponent(number)}/prescription',
      field: 'file',
      filename: 'prescription.jpg',
      bytes: bytes,
      contentType: contentType,
    );
  });

  @override
  Future<StoreOrderDetail> order(String userId, String number) =>
      _call(() async {
        final json = await _apiClient.getJson(
          'store-orders/${Uri.encodeComponent(userId)}'
          '/${Uri.encodeComponent(number)}',
        );
        return StoreOrderDetailDto.fromJson(json).detail;
      });
}
