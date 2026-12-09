import 'entities/branch.dart';

/// Where each branch pin sits inside the map box, 0..1 on both axes.
///
/// A branch with a real pin (lat/lon) is projected onto the box bounds of
/// the branches that have one; a branch without coordinates falls back to
/// the legacy mapX/mapY pair the backend still sends.
Map<String, ({double x, double y})> branchPinSpots(List<Branch> branches) {
  final pinned = branches.where((b) => b.hasPin).toList(growable: false);
  if (pinned.isEmpty) {
    return {for (final b in branches) b.id: (x: b.mapX, y: b.mapY)};
  }
  var minLat = pinned.first.lat!, maxLat = minLat;
  var minLon = pinned.first.lon!, maxLon = minLon;
  for (final b in pinned) {
    if (b.lat! < minLat) minLat = b.lat!;
    if (b.lat! > maxLat) maxLat = b.lat!;
    if (b.lon! < minLon) minLon = b.lon!;
    if (b.lon! > maxLon) maxLon = b.lon!;
  }
  final dLat = maxLat - minLat;
  final dLon = maxLon - minLon;
  return {
    for (final b in branches)
      b.id: b.hasPin
          ? (
              x: dLon == 0 ? .5 : (b.lon! - minLon) / dLon,
              y: dLat == 0 ? .5 : 1 - (b.lat! - minLat) / dLat,
            )
          : (x: b.mapX, y: b.mapY),
  };
}
