import 'package:app_core/app_core.dart';

import '../../domain/entities/store_support_message.dart';
import '../../domain/repositories/store_support_repository.dart';
import '../dto/store_support_dto.dart';

/// Store support repository against the platform backend. Reuses the
/// generic support endpoints (`/api/v1/support/{userId}/messages`) over
/// the wire — the store flavor lives in the UI, never in an import.
final class SpringBootStoreSupportRepository
    implements StoreSupportRepository {
  const SpringBootStoreSupportRepository({required ApiClient apiClient})
      : _apiClient = apiClient;

  final ApiClient _apiClient;

  StoreSupportException _failure(ApiException e) =>
      StoreSupportException('server', e.message);

  @override
  Future<List<StoreSupportMessage>> conversation(String userId) async {
    try {
      final json = await _apiClient.getJson('support/$userId/messages');
      return StoreSupportConversationDto.fromJson(json).messages;
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }

  @override
  Future<StoreSupportSendOutcome> send(String userId, String body) async {
    try {
      final json = await _apiClient
          .postJson('support/$userId/messages', body: {'body': body});
      final dto = StoreSupportSendDto.fromJson(json);
      return StoreSupportSendOutcome(
          message: dto.message, reply: dto.reply);
    } on ApiException catch (e) {
      throw _failure(e);
    }
  }
}
