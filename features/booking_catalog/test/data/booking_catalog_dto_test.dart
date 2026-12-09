import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the home payload parses every section', () {
    final dto = BookingHomeDto.fromJson(const {
      'specialties': [
        {'id': 'bspec-barber', 'name': 'حلاقة'},
      ],
      'featuredSpecialists': [
        {
          'id': 'bsp-karem',
          'name': 'أ. كريم عادل',
          'title': 'حلاقة رجالي',
          'venueName': 'صالون إليجانس',
          'rating': 4.9,
        },
      ],
      'nearbyVenues': [
        {
          'id': 'bvn-elegance',
          'name': 'صالون إليجانس',
          'tags': 'حلاقة + عناية',
          'distanceKm': 1.2,
          'priceFrom': 80,
          'nextSlotLabel': 'أقرب موعد ٤:٣٠ م',
        },
      ],
      'promo': {
        'title': 'خصم ٢٥٪ على أول حجز',
        'subtitle': 'للعملاء الجداد — على كل خدمات العناية والسبا',
        'cta': 'احجز دلوقتي',
      },
    });
    expect(dto.home.specialties.single.name, 'حلاقة');
    expect(dto.home.featuredSpecialists.single.initial, 'أ');
    expect(dto.home.nearbyVenues.single.distanceKm, 1.2);
    expect(dto.home.promo.cta, 'احجز دلوقتي');
  });

  test('the service payload parses the packages', () {
    final dto = BookingServiceDto.fromJson(const {
      'id': 'bsvc-haircut',
      'venueId': 'bvn-elegance',
      'title': 'حلاقة شعر + تحديد ذقن',
      'venueName': 'صالون إليجانس',
      'area': 'الدقي',
      'rating': 4.9,
      'reviewCount': 320,
      'durationMin': 45,
      'distanceKm': 1.2,
      'description': 'وصف',
      'priceFrom': 120,
      'packages': [
        {
          'name': 'حلاقة + ذقن',
          'description': 'قص + تحديد + غسيل',
          'durationMin': 45,
          'priceEgp': 120,
        },
      ],
    });
    expect(dto.detail.packages.single.priceEgp, 120);
    expect(dto.detail.reviewCount, 320);
  });

  test('a specialist the backend sends without a bookings label parses', () {
    final dto = BookingSpecialistDto.fromJson(const {
      'id': 'bsp-bare',
      'name': 'أ. بلا حجوزات',
      'title': 'حلاقة',
      'venueName': 'صالون إليجانس',
      'rating': 4.5,
      'yearsExperience': 3,
      'commitmentPct': 90,
      'services': <dynamic>[],
      'reviews': <dynamic>[],
    });
    expect(dto.specialist.bookingsLabel, '');
    expect(dto.specialist.yearsExperience, 3);
  });

  test('a specialist service without an id is never given its name as one', () {
    // The booking flow asks availability by id; a name sent in its place
    // reached /bookings/availability/حلاقة + ذقن and came back
    // SERVICE_NOT_FOUND on every tap of «احجز مع».
    final dto = BookingSpecialistDto.fromJson(const {
      'id': 'bsp-karem',
      'name': 'أ. كريم عادل',
      'title': 'حلاقة رجالي',
      'venueName': 'صالون إليجانس',
      'rating': 4.9,
      'yearsExperience': 8,
      'commitmentPct': 98,
      'services': [
        {'name': 'حلاقة + ذقن', 'durationMin': 45, 'priceEgp': 120},
      ],
      'reviews': <dynamic>[],
    });
    expect(dto.specialist.services.single.name, 'حلاقة + ذقن');
    expect(dto.specialist.services.single.id, isEmpty);
  });

  test('a service the backend sends without the optional fields parses', () {
    // area, rating, reviewCount and description are optional on the wire.
    // A hard cast on any of them threw, and the screen fell back to the demo.
    final dto = BookingServiceDto.fromJson(const {
      'id': 'bsvc-bare',
      'venueId': 'bvn-elegance',
      'title': 'حلاقة',
      'venueName': 'صالون إليجانس',
      'durationMin': 30,
      'distanceKm': 1.0,
      'priceFrom': 100,
      'packages': [],
    });
    expect(dto.detail.area, isNull);
    expect(dto.detail.rating, isNull);
    expect(dto.detail.reviewCount, isNull);
    expect(dto.detail.description, isNull);
    expect(dto.detail.priceFrom, 100);
  });

  test('the service payload keeps the specialist the backend sends', () {
    const base = {
      'id': 's',
      'venueId': 'v',
      'title': 't',
      'venueName': 'vn',
      'area': 'a',
      'rating': 4.5,
      'reviewCount': 1,
      'durationMin': 30,
      'distanceKm': 1.0,
      'description': 'd',
      'priceFrom': 100,
      'packages': [],
    };
    final with_ = BookingServiceDto.fromJson({
      ...base,
      'specialistId': 'bsp-karem',
      'specialistName': 'أ. كريم عادل',
    });
    expect(with_.detail.specialistName, 'أ. كريم عادل');
    expect(with_.detail.specialistId, 'bsp-karem');
    expect(BookingServiceDto.fromJson(base).detail.specialistName, isNull);
  });

  test('the specialist payload parses stats, services and reviews', () {
    final dto = BookingSpecialistDto.fromJson(const {
      'id': 'bsp-karem',
      'name': 'أ. كريم عادل',
      'title': 'حلاقة رجالي',
      'venueName': 'صالون إليجانس',
      'rating': 4.9,
      'yearsExperience': 8,
      'bookingsLabel': '٢٫٤K',
      'commitmentPct': 98,
      'services': [
        {'name': 'حلاقة + ذقن', 'durationMin': 45, 'priceEgp': 120},
      ],
      'reviews': [
        {
          'authorInitial': 'م',
          'authorName': 'محمد هشام',
          'stars': 5,
          'body': 'أحسن حلاق',
        },
      ],
    });
    expect(dto.specialist.bookingsLabel, '٢٫٤K');
    expect(dto.specialist.services.single.name, 'حلاقة + ذقن');
    expect(dto.specialist.reviews.single.stars, 5);
  });

  test(
    'specialty and specialist read iconKey and imageUrl; absent is null',
    () {
      final dto = BookingHomeDto.fromJson(const {
        'specialties': [
          {
            'id': 'a',
            'name': 'حلاقة',
            'iconKey': 'barber',
            'imageUrl': 'https://x/a.png',
          },
          {'id': 'b', 'name': 'سبا'},
        ],
        'featuredSpecialists': [
          {
            'id': 's',
            'name': 'أ. كريم',
            'title': 't',
            'venueName': 'v',
            'rating': 4.0,
            'imageUrl': 'https://x/s.png',
          },
        ],
        'nearbyVenues': [],
        'promo': {'title': 't', 'subtitle': 's', 'cta': 'c'},
      });
      expect(dto.home.specialties[0].iconKey, 'barber');
      expect(dto.home.specialties[0].imageUrl, 'https://x/a.png');
      expect(dto.home.specialties[1].iconKey, isNull);
      expect(dto.home.featuredSpecialists.single.imageUrl, 'https://x/s.png');
    },
  );

  group('venue detail dto', () {
    test('reads the contract and leaves absent optional fields null', () {
      final v = BookingVenueDto.fromJson({
        'id': 'bvn-elegance',
        'name': 'صالون إليجانس',
        'tags': 'حلاقة',
        'distanceKm': 1.2,
        'priceFrom': 80,
        'nextSlotLabel': 'اليوم',
        'iconKey': 'barber',
        'imageUrl': null,
        'services': [
          {
            'id': 's1',
            'title': 'قصّة',
            'durationMin': 45,
            'priceFrom': 80,
            'rating': 4.9,
            'reviewCount': 12,
          },
        ],
        'specialists': [
          {
            'id': 'p1',
            'name': 'كريم',
            'title': 'حلاق',
            'rating': 4.8,
            'yearsExperience': 8,
            'imageUrl': null,
          },
        ],
      }).venue;
      expect(v.iconKey, 'barber');
      expect(v.imageUrl, isNull);
      expect(v.area, isNull);
      expect(v.rating, isNull);
      expect(v.description, isNull);
      expect(v.services.single.id, 's1');
      expect(v.specialists.single.name, 'كريم');
    });

    test('a venue with no services or specialists parses', () {
      final v = BookingVenueDto.fromJson({
        'id': 'bvn-smilecare',
        'name': 'عيادة',
        'tags': 'أسنان',
        'distanceKm': 2,
        'priceFrom': 300,
        'nextSlotLabel': 'بكرة',
        'services': <dynamic>[],
        'specialists': <dynamic>[],
      }).venue;
      expect(v.services, isEmpty);
      expect(v.specialists, isEmpty);
    });
  });
}
