import 'package:app_core/app_core.dart';

import '../../domain/entities/store_payment.dart';
import '../../domain/repositories/store_payment_repository.dart';
import '../dto/store_payment_dto.dart';

/// Payments repository against the platform backend
/// (`/api/v1/payments/...`).
final class SpringBootStorePaymentRepository implements StorePaymentRepository {
  const SpringBootStorePaymentRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  StorePaymentException _failure(ApiException e) => switch (e.statusCode) {
    404 => const StorePaymentException('not_found', 'ده مش موجود'),
    400 => StorePaymentException('invalid', e.message),
    _ => StorePaymentException('server', e.message),
  };

  @override
  Future<List<StorePaymentMethod>> methods(String userId) async {
    try {
      final json = await _apiClient.getJson(
        'payments/${Uri.encodeComponent(userId)}/methods',
      );
      return (json['methods'] as List<dynamic>? ?? const [])
          .map(
            (e) => StorePaymentMethodDto.fromJson(
              e as Map<String, dynamic>,
            ).method,
          )
          .toList(growable: false);
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<StorePaymentMethod> addCard(
    String userId, {
    required String brand,
    required String last4,
    required String expiry,
  }) async {
    try {
      final json = await _apiClient.postJson(
        'payments/${Uri.encodeComponent(userId)}/methods',
        body: {
          'kind': 'CARD',
          'brand': brand,
          'last4': last4,
          'expiry': expiry,
        },
      );
      return StorePaymentMethodDto.fromJson(json).method;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<StorePaymentMethod> addWallet(
    String userId, {
    required String brand,
  }) async {
    try {
      final json = await _apiClient.postJson(
        'payments/${Uri.encodeComponent(userId)}/methods',
        body: {'kind': 'WALLET', 'brand': brand},
      );
      return StorePaymentMethodDto.fromJson(json).method;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<void> remove(String userId, int methodId) async {
    try {
      await _apiClient.deleteJson(
        'payments/${Uri.encodeComponent(userId)}/methods/$methodId',
      );
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<List<InstallmentPlan>> installments(double total) async {
    try {
      final json = await _apiClient.getJson(
        'payments/installments?total=${total.round()}',
      );
      return (json['plans'] as List<dynamic>? ?? const [])
          .map(
            (e) => InstallmentPlanDto.fromJson(e as Map<String, dynamic>).plan,
          )
          .toList(growable: false);
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }
}
