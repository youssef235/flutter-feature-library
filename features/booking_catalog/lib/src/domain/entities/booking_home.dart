import 'booking_specialty.dart';
import 'booking_venue.dart';

/// The promo banner copy (design b1).
final class BookingPromo {
  const BookingPromo({
    required this.title,
    required this.subtitle,
    required this.cta,
    this.imageUrl,
  });

  final String title;
  final String subtitle;
  final String cta;

  /// Artwork for the banner (a backend URL, or `asset:...` for demo data).
  final String? imageUrl;

  @override
  bool operator ==(Object other) =>
      other is BookingPromo &&
      other.title == title &&
      other.subtitle == subtitle &&
      other.cta == cta &&
      other.imageUrl == imageUrl;

  @override
  int get hashCode => Object.hash(title, subtitle, cta, imageUrl);
}

/// A featured specialist card on the home (design b1 أخصائيين مميزين).
final class SpecialistCard {
  const SpecialistCard({
    required this.id,
    required this.name,
    required this.title,
    required this.venueName,
    required this.rating,
    this.imageUrl,
  });

  final String? imageUrl;
  final String id;
  final String name;
  final String title;
  final String venueName;
  final double rating;

  /// The avatar letter, like the design's أ / د / س.
  String get initial => name.isEmpty ? '؟' : name.substring(0, 1);

  @override
  bool operator ==(Object other) =>
      other is SpecialistCard &&
      other.id == id &&
      other.name == name &&
      other.title == title &&
      other.venueName == venueName &&
      other.rating == rating;

  @override
  int get hashCode => Object.hash(id, name, title, venueName, rating);
}

/// The bookings home bundle (design b1).
final class BookingHome {
  const BookingHome({
    required this.specialties,
    required this.featuredSpecialists,
    required this.nearbyVenues,
    required this.promo,
  });

  final List<BookingSpecialty> specialties;
  final List<SpecialistCard> featuredSpecialists;
  final List<BookingVenue> nearbyVenues;
  final BookingPromo promo;
}
