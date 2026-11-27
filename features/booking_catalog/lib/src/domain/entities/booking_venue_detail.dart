/// A service row on a venue's detail page. The backend gives services no
/// icon or image, so none is modelled here.
final class VenueServiceItem {
  const VenueServiceItem({
    required this.id,
    required this.title,
    required this.durationMin,
    required this.priceFrom,
    this.rating,
    this.reviewCount,
  });

  final String id;
  final String title;
  final int durationMin;
  final int priceFrom;
  final double? rating;
  final int? reviewCount;
}

/// A specialist row on a venue's detail page.
final class VenueSpecialistItem {
  const VenueSpecialistItem({
    required this.id,
    required this.name,
    required this.title,
    this.rating,
    this.yearsExperience,
    this.imageUrl,
  });

  final String id;
  final String name;
  final String title;
  final double? rating;
  final int? yearsExperience;
  final String? imageUrl;

  String get initial => name.trim().isEmpty ? '؟' : name.trim().substring(0, 1);
}

/// One venue with its services and specialists. [area], [rating] and
/// [description] are optional: the backend may not send them yet, and the
/// screen shows them only when present.
final class BookingVenueDetail {
  const BookingVenueDetail({
    required this.id,
    required this.name,
    required this.tags,
    required this.distanceKm,
    required this.priceFrom,
    required this.nextSlotLabel,
    required this.services,
    required this.specialists,
    this.iconKey,
    this.imageUrl,
    this.area,
    this.rating,
    this.description,
  });

  final String id;
  final String name;
  final String tags;
  final double distanceKm;
  final int priceFrom;
  final String nextSlotLabel;
  final String? iconKey;
  final String? imageUrl;
  final String? area;
  final double? rating;
  final String? description;
  final List<VenueServiceItem> services;
  final List<VenueSpecialistItem> specialists;
}
