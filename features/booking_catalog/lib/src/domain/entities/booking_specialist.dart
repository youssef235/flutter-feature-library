/// One row of a specialist's services list (design b3 خدماته).
final class SpecialistService {
  const SpecialistService({
    required this.id,
    required this.name,
    required this.durationMin,
    required this.priceEgp,
  });

  /// The backend service id the booking flow loads availability for.
  final String id;
  final String name;
  final int durationMin;
  final int priceEgp;

  @override
  bool operator ==(Object other) =>
      other is SpecialistService &&
      other.id == id &&
      other.name == name &&
      other.durationMin == durationMin &&
      other.priceEgp == priceEgp;

  @override
  int get hashCode => Object.hash(id, name, durationMin, priceEgp);
}

/// One review card on the specialist profile (design b3 آخر التقييمات).
final class SpecialistReview {
  const SpecialistReview({
    required this.authorInitial,
    required this.authorName,
    required this.stars,
    required this.body,
  });

  final String authorInitial;
  final String authorName;
  final int stars;
  final String body;

  @override
  bool operator ==(Object other) =>
      other is SpecialistReview &&
      other.authorInitial == authorInitial &&
      other.authorName == authorName &&
      other.stars == stars &&
      other.body == body;

  @override
  int get hashCode => Object.hash(authorInitial, authorName, stars, body);
}

/// The specialist profile bundle (design b3).
final class BookingSpecialist {
  const BookingSpecialist({
    required this.id,
    required this.name,
    required this.title,
    required this.venueName,
    required this.rating,
    required this.yearsExperience,
    required this.bookingsLabel,
    required this.commitmentPct,
    required this.services,
    required this.reviews,
  });

  final String id;
  final String name;
  final String title;
  final String venueName;
  final double rating;
  final int yearsExperience;
  final String bookingsLabel;
  final int commitmentPct;
  final List<SpecialistService> services;
  final List<SpecialistReview> reviews;

  /// The avatar letter, like the design's أ.
  String get initial => name.isEmpty ? '؟' : name.substring(0, 1);
}
