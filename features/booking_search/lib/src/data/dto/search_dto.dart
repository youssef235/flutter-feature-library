import '../../domain/entities/search_venue.dart';

/// camelCase mirror of the backend search response.
final class SearchDto {
  const SearchDto._();

  static SearchResults fromJson(Map<String, dynamic> json) => SearchResults(
    query: (json['query'] as String?) ?? '',
    total: (json['total'] as num?)?.toInt(),
    venues: (json['results'] as List<dynamic>)
        .map((e) {
          final m = e as Map<String, dynamic>;
          return SearchVenue(
            id: m['id'] as String,
            name: m['name'] as String,
            category: m['category'] as String,
            // A venue nobody rated yet comes back with a null rating; casting
            // it threw and left the whole search screen spinning on a result
            // the server had already answered.
            rating: (m['rating'] as num?)?.toDouble() ?? 0,
            distanceM: (m['distanceM'] as num).toInt(),
            fromEgp: (m['fromEgp'] as num).toInt(),
            availability: m['availability'] as String,
            openNow: m['openNow'] as bool,
            iconKey: m['iconKey'] as String?,
            imageUrl: m['imageUrl'] as String?,
          );
        })
        .toList(growable: false),
  );
}
