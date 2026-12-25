import '../../domain/entities/booking_home.dart';
import '../../domain/entities/booking_service_detail.dart';
import '../../domain/entities/booking_specialist.dart';
import '../../domain/entities/booking_specialty.dart';
import '../../domain/entities/booking_venue.dart';
import '../../domain/entities/booking_venue_detail.dart';

/// The home payload (design b1): camelCase keys, mirrored
/// field-for-field with the backend BookingHomeResponse.
final class BookingHomeDto {
  const BookingHomeDto({required this.home});

  final BookingHome home;

  factory BookingHomeDto.fromJson(Map<String, dynamic> json) {
    final promoJson = json['promo'] as Map<String, dynamic>;
    return BookingHomeDto(
      home: BookingHome(
        specialties: (json['specialties'] as List<dynamic>? ?? const [])
            .map((e) {
              final m = e as Map<String, dynamic>;
              return BookingSpecialty(
                id: m['id'] as String,
                name: m['name'] as String,
                iconKey: m['iconKey'] as String?,
                imageUrl: m['imageUrl'] as String?,
              );
            })
            .toList(growable: false),
        featuredSpecialists:
            (json['featuredSpecialists'] as List<dynamic>? ?? const [])
                .map((e) {
                  final m = e as Map<String, dynamic>;
                  return SpecialistCard(
                    id: m['id'] as String,
                    name: m['name'] as String,
                    title: m['title'] as String,
                    venueName: m['venueName'] as String,
                    rating: (m['rating'] as num).toDouble(),
                    imageUrl: m['imageUrl'] as String?,
                  );
                })
                .toList(growable: false),
        nearbyVenues: (json['nearbyVenues'] as List<dynamic>? ?? const [])
            .map((e) {
              final m = e as Map<String, dynamic>;
              return BookingVenue(
                id: m['id'] as String,
                name: m['name'] as String,
                tags: (m['tags'] as String?) ?? '',
                distanceKm: (m['distanceKm'] as num?)?.toDouble() ?? 0,
                priceFrom: (m['priceFrom'] as num?)?.toInt() ?? 0,
                // A venue with no upcoming appointment sends null here. The
                // hard cast threw, so one venue without a next slot turned the
                // whole home screen into «تعذّر التحميل».
                nextSlotLabel: (m['nextSlotLabel'] as String?) ?? '',
              );
            })
            .toList(growable: false),
        promo: BookingPromo(
          title: promoJson['title'] as String,
          subtitle: promoJson['subtitle'] as String,
          cta: promoJson['cta'] as String,
        ),
      ),
    );
  }
}

/// The service detail payload (design b2).
final class BookingServiceDto {
  const BookingServiceDto({required this.detail});

  final BookingServiceDetail detail;

  factory BookingServiceDto.fromJson(Map<String, dynamic> json) {
    return BookingServiceDto(
      detail: BookingServiceDetail(
        id: json['id'] as String,
        venueId: json['venueId'] as String,
        title: json['title'] as String,
        venueName: json['venueName'] as String,
        // Optional on the wire: the backend may not send them yet, and a
        // hard cast on a null threw the screen back onto the demo data.
        area: json['area'] as String?,
        rating: (json['rating'] as num?)?.toDouble(),
        reviewCount: (json['reviewCount'] as num?)?.toInt(),
        durationMin: (json['durationMin'] as num).toInt(),
        distanceKm: (json['distanceKm'] as num).toDouble(),
        description: json['description'] as String?,
        priceFrom: (json['priceFrom'] as num).toInt(),
        specialistId: json['specialistId'] as String?,
        specialistName: json['specialistName'] as String?,
        packages: (json['packages'] as List<dynamic>? ?? const [])
            .map((e) {
              final m = e as Map<String, dynamic>;
              return BookingPackage(
                name: m['name'] as String,
                description: m['description'] as String,
                durationMin: (m['durationMin'] as num).toInt(),
                priceEgp: (m['priceEgp'] as num).toInt(),
              );
            })
            .toList(growable: false),
      ),
    );
  }
}

/// The specialist profile payload (design b3).
final class BookingSpecialistDto {
  const BookingSpecialistDto({required this.specialist});

  final BookingSpecialist specialist;

  factory BookingSpecialistDto.fromJson(Map<String, dynamic> json) {
    return BookingSpecialistDto(
      specialist: BookingSpecialist(
        id: json['id'] as String,
        name: json['name'] as String,
        title: json['title'] as String,
        venueName: json['venueName'] as String,
        rating: (json['rating'] as num).toDouble(),
        yearsExperience: (json['yearsExperience'] as num).toInt(),
        bookingsLabel: json['bookingsLabel'] as String? ?? '',
        commitmentPct: (json['commitmentPct'] as num).toInt(),
        services: (json['services'] as List<dynamic>? ?? const [])
            .map((e) {
              final m = e as Map<String, dynamic>;
              return SpecialistService(
                // The service's own id, never its name: the booking flow
                // asks availability by id, so a name here sent
                // /bookings/availability/حلاقة + ذقن and came back
                // SERVICE_NOT_FOUND. Empty means the server sent no id and
                // the CTA stays off rather than failing on a tap.
                id: (m['id'] as String?) ?? '',
                name: m['name'] as String,
                durationMin: (m['durationMin'] as num).toInt(),
                priceEgp: (m['priceEgp'] as num).toInt(),
              );
            })
            .toList(growable: false),
        reviews: (json['reviews'] as List<dynamic>? ?? const [])
            .map((e) {
              final m = e as Map<String, dynamic>;
              return SpecialistReview(
                authorInitial: m['authorInitial'] as String,
                authorName: m['authorName'] as String,
                stars: (m['stars'] as num).toInt(),
                body: m['body'] as String,
              );
            })
            .toList(growable: false),
      ),
    );
  }
}

/// The venue detail payload (`GET booking-catalog/venues/{venueId}`).
/// Optional fields (area, rating, description, icon, image) are read only
/// when present; anything missing stays null instead of being invented.
final class BookingVenueDto {
  const BookingVenueDto({required this.venue});

  final BookingVenueDetail venue;

  static double? _d(Object? v) => v is num ? v.toDouble() : null;
  static String? _s(Object? v) => v is String && v.trim().isNotEmpty ? v : null;

  factory BookingVenueDto.fromJson(Map<String, dynamic> json) {
    final services = (json['services'] as List<dynamic>? ?? const [])
        .map((e) {
          final m = e as Map<String, dynamic>;
          return VenueServiceItem(
            id: m['id'] as String,
            title: m['title'] as String,
            durationMin: (m['durationMin'] as num? ?? 0).toInt(),
            priceFrom: (m['priceFrom'] as num? ?? 0).toInt(),
            rating: _d(m['rating']),
            reviewCount: (m['reviewCount'] as num?)?.toInt(),
          );
        })
        .toList(growable: false);
    final specialists = (json['specialists'] as List<dynamic>? ?? const [])
        .map((e) {
          final m = e as Map<String, dynamic>;
          return VenueSpecialistItem(
            id: m['id'] as String,
            name: m['name'] as String,
            title: (m['title'] as String?) ?? '',
            rating: _d(m['rating']),
            yearsExperience: (m['yearsExperience'] as num?)?.toInt(),
            imageUrl: _s(m['imageUrl']),
          );
        })
        .toList(growable: false);
    return BookingVenueDto(
      venue: BookingVenueDetail(
        id: json['id'] as String,
        name: json['name'] as String,
        tags: (json['tags'] as String?) ?? '',
        distanceKm: _d(json['distanceKm']) ?? 0,
        priceFrom: (json['priceFrom'] as num? ?? 0).toInt(),
        nextSlotLabel: (json['nextSlotLabel'] as String?) ?? '',
        iconKey: _s(json['iconKey']),
        imageUrl: _s(json['imageUrl']),
        area: _s(json['area']),
        rating: _d(json['rating']),
        description: _s(json['description']),
        services: services,
        specialists: specialists,
      ),
    );
  }
}
