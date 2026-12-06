/// A nearby venue card on the bookings home (design b1 قريب منك).
final class BookingVenue {
  const BookingVenue({
    required this.id,
    required this.name,
    required this.tags,
    required this.distanceKm,
    required this.priceFrom,
    required this.nextSlotLabel,
    this.iconKey,
    this.imageUrl,
  });

  final String id;
  final String name;
  final String tags;
  final double distanceKm;
  final int priceFrom;
  final String nextSlotLabel;

  /// The venue's picture: a backend URL, or `asset:...` for demo data.
  final String? iconKey;
  final String? imageUrl;

  @override
  bool operator ==(Object other) =>
      other is BookingVenue &&
      other.id == id &&
      other.name == name &&
      other.tags == tags &&
      other.distanceKm == distanceKm &&
      other.priceFrom == priceFrom &&
      other.nextSlotLabel == nextSlotLabel;

  @override
  int get hashCode =>
      Object.hash(id, name, tags, distanceKm, priceFrom, nextSlotLabel);
}
