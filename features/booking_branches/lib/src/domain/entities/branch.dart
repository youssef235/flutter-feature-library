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
  });

  final String id;
  final String name;
  final String address;
  final double distanceKm;

  /// e.g. ١١ م.
  final String closesAt;
  final bool open;

  /// Pin position on the map canvas, 0..1.
  final double mapX;
  final double mapY;
}
