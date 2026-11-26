import '../../domain/entities/loyalty_account.dart';
import '../../domain/repositories/loyalty_repository.dart';

/// Wire DTO for the backend `LoyaltyOverviewResponse`: camelCase keys.
final class LoyaltyOverviewDto {
  const LoyaltyOverviewDto({required this.overview});

  final LoyaltyOverview overview;

  factory LoyaltyOverviewDto.fromJson(Map<String, dynamic> json) {
    final rewards = (json['rewards'] as List<dynamic>? ?? const [])
        .map((e) => e as Map<String, dynamic>)
        .map((r) => LoyaltyReward(
              id: r['id'] as String,
              title: r['title'] as String,
              subtitle: r['subtitle'] as String? ?? '',
              cost: (r['cost'] as num).toInt(),
              locked: r['locked'] as bool? ?? false,
            ))
        .toList(growable: false);
    final history = (json['history'] as List<dynamic>? ?? const [])
        .map((e) => e as Map<String, dynamic>)
        .map((h) => LoyaltyHistoryEntry(
              label: h['label'] as String,
              pointsDelta: (h['pointsDelta'] as num).toInt(),
              at: h['at'] == null
                  ? null
                  : DateTime.parse(h['at'] as String),
            ))
        .toList(growable: false);
    return LoyaltyOverviewDto(
      overview: LoyaltyOverview(
        account: LoyaltyAccount(
          points: (json['points'] as num).toInt(),
          lifetimePoints: (json['lifetimePoints'] as num).toInt(),
          tierLabel: json['tierLabel'] as String,
          nextTierLabel: json['nextTierLabel'] as String?,
          pointsToNextTier: (json['pointsToNextTier'] as num? ?? 0).toInt(),
          nextTierPerks: json['nextTierPerks'] as String?,
        ),
        rewards: rewards,
        history: history,
      ),
    );
  }
}
