import 'package:app_core/app_core.dart';

import '../../domain/repositories/loyalty_repository.dart';
import '../dto/loyalty_dto.dart';
import '../../loyalty_strings.dart';

/// Loyalty repository against the platform backend
/// (`/api/v1/loyalty/{userId}`).
final class SpringBootLoyaltyRepository implements LoyaltyRepository {
  const SpringBootLoyaltyRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  LoyaltyException _failure(ApiException e) => switch (e.statusCode) {
    404 => LoyaltyException(
      'not_found',
      LoyaltyStrings.forAppLanguage.notFound,
    ),
    _ => LoyaltyException('server', e.message),
  };

  @override
  Future<LoyaltyOverview> overview(String userId) async {
    try {
      final json = await _apiClient.getJson('loyalty/$userId');
      return LoyaltyOverviewDto.fromJson(json).overview;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<LoyaltyOverview> redeem(String userId, String rewardId) async {
    try {
      final json = await _apiClient.postJson(
        'loyalty/$userId/redeem/$rewardId',
      );
      return LoyaltyOverviewDto.fromJson(json).overview;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }
}
