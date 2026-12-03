import '../../domain/entities/search_venue.dart';
import '../../domain/repositories/booking_search_repository.dart';

/// Offline catalog mirroring the five design b11 cards.
final class FakeBookingSearchRepository implements BookingSearchRepository {
  static const _catalog = <(SearchVenue, String)>[
    (
      SearchVenue(
        id: 'v-serene',
        name: 'سبا سيرين',
        category: 'مساج + عناية',
        rating: 4.8,
        distanceM: 800,
        fromEgp: 450,
        availability: 'متاح النهاردة',
        openNow: true,
      ),
      'سبا مساج عناية',
    ),
    (
      SearchVenue(
        id: 'v-orchid',
        name: 'أوركيد سبا',
        category: 'سبا سيدات',
        rating: 4.7,
        distanceM: 1400,
        fromEgp: 380,
        availability: 'متاح النهاردة',
        openNow: true,
      ),
      'سبا سيدات',
    ),
    (
      SearchVenue(
        id: 'v-power',
        name: 'جيم باور زون',
        category: 'تدريب + مساج رياضي',
        rating: 4.6,
        distanceM: 1900,
        fromEgp: 250,
        availability: 'بكرة',
        openNow: false,
      ),
      'سبا جيم تدريب مساج',
    ),
    (
      SearchVenue(
        id: 'v-nile',
        name: 'مركز النيل الطبي',
        category: 'تجميل + سبا طبي',
        rating: 4.9,
        distanceM: 2300,
        fromEgp: 600,
        availability: 'السبت',
        openNow: false,
      ),
      'سبا تجميل طبي',
    ),
    (
      SearchVenue(
        id: 'v-harmony',
        name: 'هارموني سبا',
        category: 'حمام مغربي',
        rating: 4.5,
        distanceM: 3100,
        fromEgp: 320,
        availability: 'متاح النهاردة',
        openNow: true,
      ),
      'سبا حمام مغربي',
    ),
    // The home screen's specialties (حلاقة، أسنان، تدريب) land here with
    // their name as the query: every specialty needs a matching venue or
    // the demo search comes back empty.
    (
      SearchVenue(
        id: 'v-elegance',
        name: 'صالون إليجانس',
        category: 'حلاقة + عناية',
        rating: 4.9,
        distanceM: 1200,
        fromEgp: 80,
        availability: 'أقرب موعد ٤:٣٠ م',
        openNow: true,
      ),
      'حلاقة صالون عناية',
    ),
    (
      SearchVenue(
        id: 'v-smile',
        name: 'عيادة سمايل كير',
        category: 'أسنان',
        rating: 4.8,
        distanceM: 2000,
        fromEgp: 300,
        availability: 'أقرب موعد بكرة',
        openNow: true,
      ),
      'أسنان عيادة دكتور',
    ),
    (
      SearchVenue(
        id: 'v-protrainer',
        name: 'برو ترينر ستوديو',
        category: 'تدريب شخصي',
        rating: 4.9,
        distanceM: 900,
        fromEgp: 200,
        availability: 'متاح النهاردة',
        openNow: true,
      ),
      'تدريب جيم كابتن',
    ),
  ];

  @override
  Future<SearchResults> search(String query, SearchSort sort) async {
    await Future<void>.delayed(const Duration(milliseconds: 50));
    final q = query.trim();
    var hits = [
      for (final (v, kw) in _catalog)
        if (q.isEmpty || '${v.name} ${v.category} $kw'.contains(q)) v,
    ];
    switch (sort) {
      case SearchSort.nearest:
        hits.sort((a, b) => a.distanceM.compareTo(b.distanceM));
      case SearchSort.rating:
        hits.sort((a, b) => b.rating.compareTo(a.rating));
      case SearchSort.cheapest:
        hits.sort((a, b) => a.fromEgp.compareTo(b.fromEgp));
      case SearchSort.open:
        hits = hits.where((v) => v.openNow).toList()
          ..sort((a, b) => a.distanceM.compareTo(b.distanceM));
    }
    return SearchResults(query: q, venues: hits);
  }
}
