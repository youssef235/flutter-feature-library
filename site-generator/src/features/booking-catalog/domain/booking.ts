/**
 * The booking catalogue as the site speaks about it: plain data and a port.
 *
 * The wire shape is the app's own (`/booking-catalog/*`), mirrored field for
 * field, so a specialist, a venue or a price cannot disagree between the app
 * and the site.
 */

export type BookingSpecialty = { id: string; name: string; iconKey: string | null; imageUrl: string | null };

export type SpecialistCard = {
  id: string;
  name: string;
  title: string;
  venueName: string;
  rating: number;
  imageUrl: string | null;
};

export type BookingVenue = {
  id: string;
  name: string;
  tags: string;
  distanceKm: number;
  priceFrom: number;
  nextSlotLabel: string;
  iconKey: string | null;
  imageUrl: string | null;
};

export type BookingPromo = { title: string; subtitle: string; cta: string };

export type BookingHome = {
  specialties: BookingSpecialty[];
  featuredSpecialists: SpecialistCard[];
  nearbyVenues: BookingVenue[];
  promo: BookingPromo;
};

/** A service as a venue lists it: the id is what the booking flow asks by. */
export type VenueService = {
  id: string;
  title: string;
  durationMin: number;
  priceFrom: number;
  rating: number;
  reviewCount: number;
};

export type VenueSpecialist = {
  id: string;
  name: string;
  title: string;
  rating: number;
  yearsExperience: number;
  imageUrl: string | null;
};

export type BookingVenueDetail = {
  venue: BookingVenue;
  services: VenueService[];
  specialists: VenueSpecialist[];
};

export type SpecialistService = { id: string; name: string; durationMin: number; priceEgp: number };

export type SpecialistReview = { authorInitial: string; authorName: string; stars: number; body: string };

export type BookingSpecialist = {
  id: string;
  name: string;
  title: string;
  venueName: string;
  rating: number;
  yearsExperience: number;
  bookingsLabel: string;
  commitmentPct: number;
  specialtyId: string;
  services: SpecialistService[];
  reviews: SpecialistReview[];
  imageUrl: string | null;
};

export type BookingPackage = { name: string; description: string; durationMin: number; priceEgp: number };

export type BookingService = {
  id: string;
  venueId: string;
  title: string;
  venueName: string;
  area: string;
  rating: number;
  reviewCount: number;
  durationMin: number;
  distanceKm: number;
  description: string;
  priceFrom: number;
  packages: BookingPackage[];
  specialistId: string;
  specialistName: string;
};

export const emptyPromo: BookingPromo = { title: '', subtitle: '', cta: '' };

export const emptyHome: BookingHome = {
  specialties: [],
  featuredSpecialists: [],
  nearbyVenues: [],
  promo: emptyPromo,
};

export function specialistsFor(home: BookingHome, specialtyId: string | null): SpecialistCard[] {
  if (!specialtyId) return home.featuredSpecialists;
  const chosen = home.featuredSpecialists.filter((card) => card.id === specialtyId);
  return chosen.length > 0 ? chosen : home.featuredSpecialists;
}

export type BookingCatalogRepository = {
  home(): Promise<BookingHome>;
  venue(id: string): Promise<BookingVenueDetail | null>;
  specialist(id: string): Promise<BookingSpecialist | null>;
  service(id: string): Promise<BookingService | null>;
};
