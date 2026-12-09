import 'package:app_core/app_core.dart';

import '../../domain/entities/branch.dart';
import '../../domain/repositories/booking_branches_repository.dart';
import '../dto/branches_dto.dart';

/// Branches from `/api/v1/booking-branches`.
final class SpringBootBookingBranchesRepository
    implements BookingBranchesRepository {
  const SpringBootBookingBranchesRepository({required ApiClient apiClient})
    : _apiClient = apiClient;

  final ApiClient _apiClient;

  @override
  Future<List<Branch>> list() async {
    try {
      return BranchesDto.fromJson(await _apiClient.getJson('booking-branches'));
    } on ApiException catch (e) {
      throw BookingBranchesException(e.message);
    } catch (_) {
      // A malformed payload must land on the retry state, never on a
      // spinner that never stops.
      throw const BookingBranchesException(genericServerMessage);
    }
  }
}
