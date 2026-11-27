enum SearchSort { nearest, rating, cheapest, open }

final class SearchVenue {
  const SearchVenue({
    required this.id,
    required this.name,
    required this.category,
    required this.rating,
    required this.distanceM,
    required this.fromEgp,
    required this.availability,
    required this.openNow,
    this.iconKey,
    this.imageUrl,
  });

  final String id;
  final String name;
  final String category;
  final double rating;
  final int distanceM;
  final int fromEgp;

  /// متاح النهاردة / بكرة / السبت.
  final String availability;
  final bool openNow;
  final String? iconKey;
  final String? imageUrl;
}

final class SearchResults {
  const SearchResults({required this.query, required this.venues});

  final String query;
  final List<SearchVenue> venues;
}
