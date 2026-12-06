import '../../domain/entities/booking_home.dart';
import '../../domain/entities/booking_service_detail.dart';
import '../../domain/entities/booking_specialist.dart';
import '../../domain/entities/booking_specialty.dart';
import '../../domain/entities/booking_venue.dart';
import '../../domain/entities/booking_venue_detail.dart';
import '../../domain/repositories/booking_catalog_repository.dart';

/// Offline booking catalog seeded with the design's exact data
/// (b1-b3). Mirrors the backend's the backend seeder so the feature is
/// fully usable offline.
final class FakeBookingCatalogRepository implements BookingCatalogRepository {
  static const _delay = Duration(milliseconds: 50);

  static const _specialties = [
    BookingSpecialty(
      id: 'bspec-barber',
      name: 'حلاقة',
      imageUrl: 'asset:assets/placeholders/spec-barber.png',
    ),
    BookingSpecialty(
      id: 'bspec-dental',
      name: 'أسنان',
      imageUrl: 'asset:assets/placeholders/spec-dental.png',
    ),
    BookingSpecialty(
      id: 'bspec-spa',
      name: 'سبا',
      imageUrl: 'asset:assets/placeholders/spec-spa.png',
    ),
    BookingSpecialty(
      id: 'bspec-training',
      name: 'تدريب',
      imageUrl: 'asset:assets/placeholders/spec-training.png',
    ),
  ];

  static const _venues = [
    BookingVenue(
      id: 'bvn-elegance',
      name: 'صالون إليجانس',
      imageUrl: 'asset:assets/placeholders/venue-salon.png',
      tags: 'حلاقة + عناية',
      distanceKm: 1.2,
      priceFrom: 80,
      nextSlotLabel: 'أقرب موعد ٤:٣٠ م',
    ),
    BookingVenue(
      id: 'bvn-smilecare',
      name: 'عيادة سمايل كير',
      imageUrl: 'asset:assets/placeholders/venue-clinic.png',
      tags: 'أسنان',
      distanceKm: 2.0,
      priceFrom: 300,
      nextSlotLabel: 'أقرب موعد بكرة',
    ),
  ];

  static const _featured = [
    SpecialistCard(
      id: 'bsp-karem',
      name: 'أ. كريم عادل',
      title: 'حلاقة رجالي',
      venueName: 'صالون إليجانس',
      rating: 4.9,
    ),
    SpecialistCard(
      id: 'bsp-mariam',
      name: 'د. مريم سعيد',
      title: 'أسنان',
      venueName: 'عيادة سمايل كير',
      rating: 4.8,
    ),
    SpecialistCard(
      id: 'bsp-saif',
      name: 'كابتن سيف',
      title: 'تدريب شخصي',
      venueName: 'جيم فيت زون',
      rating: 4.9,
    ),
  ];

  static const _home = BookingHome(
    specialties: _specialties,
    featuredSpecialists: _featured,
    nearbyVenues: _venues,
    promo: BookingPromo(
      imageUrl: 'asset:assets/placeholders/promo-first-booking.png',
      title: 'خصم ٢٥٪ على أول حجز',
      subtitle: 'للعملاء الجداد — على كل خدمات العناية والسبا',
      cta: 'احجز دلوقتي',
    ),
  );

  static const _haircut = BookingServiceDetail(
    id: 'bsvc-haircut',
    venueId: 'bvn-elegance',
    title: 'حلاقة شعر + تحديد ذقن',
    venueName: 'صالون إليجانس',
    area: 'الدقي',
    rating: 4.9,
    reviewCount: 320,
    durationMin: 45,
    distanceKm: 1.2,
    description:
        'الحلاقة عندنا مش مجرد قصة شعر — استشارة سريعة للوك '
        'اللي يناسبك، أدوات معقمة لكل عميل، ومنتجات أصلية. ممكن تختار '
        'الحلاق اللي تحبه من الخطوة الجاية.',
    priceFrom: 120,
    packages: [
      BookingPackage(
        name: 'حلاقة عادية',
        description: 'قص + تصفيف',
        durationMin: 30,
        priceEgp: 80,
      ),
      BookingPackage(
        name: 'حلاقة + ذقن',
        description: 'قص + تحديد + غسيل',
        durationMin: 45,
        priceEgp: 120,
      ),
      BookingPackage(
        name: 'الباقة الكاملة',
        description: 'حلاقة + ذقن + مساج + تنظيف بشرة',
        durationMin: 75,
        priceEgp: 200,
      ),
    ],
  );

  static const _karem = BookingSpecialist(
    id: 'bsp-karem',
    name: 'أ. كريم عادل',
    title: 'حلاقة رجالي',
    venueName: 'صالون إليجانس',
    rating: 4.9,
    yearsExperience: 8,
    bookingsLabel: '٢٫٤K',
    commitmentPct: 98,
    services: [
      SpecialistService(
        id: 'bsvc-haircut',
        name: 'حلاقة + ذقن',
        durationMin: 45,
        priceEgp: 120,
      ),
      SpecialistService(
        id: 'bsvc-full-package',
        name: 'الباقة الكاملة',
        durationMin: 75,
        priceEgp: 200,
      ),
    ],
    reviews: [
      SpecialistReview(
        authorInitial: 'م',
        authorName: 'محمد هشام',
        stars: 5,
        body:
            'أحسن حلاق في المنطقة، بينضف مكينته قدامك وبياخد وقته '
            'معاك. بقالي سنة بحجز معاه.',
      ),
      SpecialistReview(
        authorInitial: 'ط',
        authorName: 'طارق فؤاد',
        stars: 5,
        body:
            'دقته في المواعيد ممتازة، والقصة طلعت زي ما اتفقنا '
            'بالظبط.',
      ),
    ],
  );

  @override
  Future<BookingHome> home() async {
    await Future<void>.delayed(_delay);
    return _home;
  }

  @override
  Future<BookingServiceDetail> serviceDetail(String serviceId) async {
    await Future<void>.delayed(_delay);
    if (serviceId == _haircut.id) return _haircut;
    throw const BookingCatalogException('not_found', 'الخدمة دي مش موجودة');
  }

  @override
  Future<BookingSpecialist> specialist(String specialistId) async {
    await Future<void>.delayed(_delay);
    return switch (specialistId) {
      'bsp-karem' => _karem,
      'bsp-mariam' => const BookingSpecialist(
        id: 'bsp-mariam',
        name: 'د. مريم سعيد',
        title: 'أسنان',
        venueName: 'عيادة سمايل كير',
        rating: 4.8,
        yearsExperience: 10,
        bookingsLabel: '١٫٨K',
        commitmentPct: 96,
        services: [
          SpecialistService(
            id: 'bsvc-dental-checkup',
            name: 'كشف + تنظيف أسنان',
            durationMin: 30,
            priceEgp: 300,
          ),
        ],
        reviews: [],
      ),
      'bsp-saif' => const BookingSpecialist(
        id: 'bsp-saif',
        name: 'كابتن سيف',
        title: 'تدريب شخصي',
        venueName: 'جيم فيت زون',
        rating: 4.9,
        yearsExperience: 6,
        bookingsLabel: '٩٨٠',
        commitmentPct: 99,
        services: [
          SpecialistService(
            id: 'bsvc-training-session',
            name: 'حصة تدريب شخصي',
            durationMin: 60,
            priceEgp: 350,
          ),
        ],
        reviews: [],
      ),
      _ => throw const BookingCatalogException(
        'not_found',
        'الأخصائي ده مش موجود',
      ),
    };
  }

  @override
  Future<BookingVenueDetail> venueDetail(String venueId) async {
    await Future<void>.delayed(_delay);
    for (final v in _venues) {
      if (v.id != venueId) continue;
      final elegance = v.id == 'bvn-elegance';
      return BookingVenueDetail(
        id: v.id,
        name: v.name,
        tags: v.tags,
        distanceKm: v.distanceKm,
        priceFrom: v.priceFrom,
        nextSlotLabel: v.nextSlotLabel,
        services: elegance
            ? const [
                VenueServiceItem(
                  id: 'bsvc-haircut',
                  title: 'قصّة شعر',
                  durationMin: 45,
                  priceFrom: 80,
                  rating: 4.9,
                  reviewCount: 120,
                ),
              ]
            : const [],
        specialists: elegance
            ? const [
                VenueSpecialistItem(
                  id: 'bsp-karem',
                  name: 'أ. كريم عادل',
                  title: 'حلاقة رجالي',
                  rating: 4.9,
                  yearsExperience: 8,
                ),
              ]
            : const [],
      );
    }
    throw const BookingCatalogException(
      'not_found',
      'المكان ده مش موجود أو اتشال.',
    );
  }
}
