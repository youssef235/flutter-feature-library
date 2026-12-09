final class Branch {
  const Branch({
    required this.id,
    required this.name,
    required this.address,
    required this.distanceKm,
    required this.closesAt,
    required this.open,
    required this.mapX,
    required this.mapY,
    this.lat,
    this.lon,
  });

  final String id;
  final String name;
  final String address;
  final double distanceKm;

  /// e.g. ١١ م.
  final String closesAt;
  final bool open;

  /// Legacy pin position on the map canvas, 0..1. The backend still sends
  /// it as 0 by design; the real position comes from [lat]/[lon].
  final double mapX;
  final double mapY;

  /// The branch pin on the real map, when the branch has one.
  final double? lat;
  final double? lon;

  bool get hasPin => lat != null && lon != null;
}
