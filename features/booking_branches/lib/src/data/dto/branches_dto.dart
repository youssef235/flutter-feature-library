import '../../domain/entities/branch.dart';

/// camelCase mirror of the backend `{"branches":[...]}` response.
final class BranchesDto {
  const BranchesDto._();

  static List<Branch> fromJson(Map<String, dynamic> json) =>
      (json['branches'] as List<dynamic>)
          .map((e) {
            final m = e as Map<String, dynamic>;
            return Branch(
              id: m['id'] as String,
              name: m['name'] as String,
              address: m['address'] as String,
              // The backend sends null for a branch with no coordinates yet.
              distanceKm: (m['distanceKm'] as num?)?.toDouble() ?? 0,
              closesAt: m['closesAt'] as String,
              open: m['open'] as bool,
              mapX: (m['mapX'] as num?)?.toDouble() ?? 0,
              mapY: (m['mapY'] as num?)?.toDouble() ?? 0,
              lat: (m['lat'] as num?)?.toDouble(),
              lon: (m['lon'] as num?)?.toDouble(),
            );
          })
          .toList(growable: false);
}
