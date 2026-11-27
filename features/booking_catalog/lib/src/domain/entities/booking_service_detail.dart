/// One selectable package on the service detail (design b2 اختار
/// الباقة).
final class BookingPackage {
  const BookingPackage({
    required this.name,
    required this.description,
    required this.durationMin,
    required this.priceEgp,
  });

  final String name;
  final String description;
  final int durationMin;
  final int priceEgp;

  @override
  bool operator ==(Object other) =>
      other is BookingPackage &&
      other.name == name &&
      other.description == description &&
      other.durationMin == durationMin &&
      other.priceEgp == priceEgp;

  @override
  int get hashCode => Object.hash(name, description, durationMin, priceEgp);
}

/// The service detail bundle (design b2).
final class BookingServiceDetail {
  const BookingServiceDetail({
    required this.id,
    required this.venueId,
    required this.title,
    required this.venueName,
    required this.area,
    required this.rating,
    required this.reviewCount,
    required this.durationMin,
    required this.distanceKm,
    required this.description,
    required this.priceFrom,
    required this.packages,
    this.specialistId,
    this.specialistName,
  });

  final String id;
  final String venueId;
  final String title;
  final String venueName;
  final String area;
  final double rating;
  final int reviewCount;
  final int durationMin;
  final double distanceKm;
  final String description;
  final int priceFrom;
  final List<BookingPackage> packages;

  /// The service's own specialist, when the backend sends one.
  final String? specialistId;
  final String? specialistName;
}
