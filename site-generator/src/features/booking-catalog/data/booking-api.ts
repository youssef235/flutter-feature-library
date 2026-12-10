/**
 * The booking catalogue's data layer: the app's own `/booking-catalog/*`.
 *
 * Nothing above this file knows a URL. A service that is not there answers
 * null, not an error: a page says "مش موجود" instead of falling over.
 */

import { HttpError, type Transport } from '@/lib/http';
import {
  emptyHome,
  emptyPromo,
  type BookingCatalogRepository,
  type BookingHome,
  type BookingPackage,
  type BookingSpecialist,
  type BookingService,
  type BookingSpecialty,
  type BookingVenue,
  type BookingVenueDetail,
  type SpecialistCard,
  type SpecialistReview,
  type SpecialistService,
  type VenueService,
  type VenueSpecialist,
} from '../domain/booking';

const text = (value: unknown): string => (typeof value === 'string' ? value.trim() : '');
const num = (value: unknown, fallback = 0): number =>
  typeof value === 'number' && Number.isFinite(value) ? value : fallback;
const list = (value: unknown): Record<string, unknown>[] =>
  Array.isArray(value) ? value.map((entry) => (entry ?? {}) as Record<string, unknown>) : [];
const optionalText = (value: unknown): string | null => text(value) || null;

function parseSpecialty(raw: Record<string, unknown>): BookingSpecialty {
  return {
    id: text(raw.id),
    name: text(raw.name),
    iconKey: optionalText(raw.iconKey),
    imageUrl: optionalText(raw.imageUrl),
  };
}

function parseCard(raw: Record<string, unknown>): SpecialistCard {
  return {
    id: text(raw.id),
    name: text(raw.name),
    title: text(raw.title),
    venueName: text(raw.venueName),
    rating: num(raw.rating),
    imageUrl: optionalText(raw.imageUrl),
  };
}

export function parseVenue(raw: Record<string, unknown>): BookingVenue {
  return {
    id: text(raw.id),
    name: text(raw.name),
    tags: text(raw.tags),
    distanceKm: num(raw.distanceKm),
    priceFrom: num(raw.priceFrom),
    nextSlotLabel: text(raw.nextSlotLabel),
    iconKey: optionalText(raw.iconKey),
    imageUrl: optionalText(raw.imageUrl),
  };
}

export function parseHome(raw: unknown): BookingHome {
  const source = (raw ?? {}) as Record<string, unknown>;
  const promo = (source.promo ?? {}) as Record<string, unknown>;
  return {
    ...emptyHome,
    specialties: list(source.specialties).map(parseSpecialty),
    featuredSpecialists: list(source.featuredSpecialists).map(parseCard),
    nearbyVenues: list(source.nearbyVenues).map(parseVenue),
    promo: {
      title: text(promo.title),
      subtitle: text(promo.subtitle),
      cta: text(promo.cta),
    } satisfies typeof emptyPromo,
  };
}

export function parseVenueDetail(raw: unknown): BookingVenueDetail | null {
  const source = (raw ?? {}) as Record<string, unknown>;
  const venue = parseVenue((source.venue ?? source) as Record<string, unknown>);
  if (!venue.id) return null;
  const services: VenueService[] = list(source.services).map((entry) => ({
    id: text(entry.id),
    title: text(entry.title),
    durationMin: num(entry.durationMin),
    priceFrom: num(entry.priceFrom),
    rating: num(entry.rating),
    reviewCount: num(entry.reviewCount),
  }));
  const specialists: VenueSpecialist[] = list(source.specialists).map((entry) => ({
    id: text(entry.id),
    name: text(entry.name),
    title: text(entry.title),
    rating: num(entry.rating),
    yearsExperience: num(entry.yearsExperience),
    imageUrl: optionalText(entry.imageUrl),
  }));
  return { venue, services, specialists };
}

export function parseSpecialist(raw: unknown): BookingSpecialist | null {
  const source = (raw ?? {}) as Record<string, unknown>;
  if (!text(source.id)) return null;
  const services: SpecialistService[] = list(source.services).map((entry) => ({
    // The service's own id, never its name: availability is asked by id.
    // Empty means the server sent none and the page offers no booking CTA.
    id: text(entry.id),
    name: text(entry.name),
    durationMin: num(entry.durationMin),
    priceEgp: num(entry.priceEgp),
  }));
  const reviews: SpecialistReview[] = list(source.reviews).map((entry) => ({
    authorInitial: text(entry.authorInitial),
    authorName: text(entry.authorName),
    stars: num(entry.stars),
    body: text(entry.body),
  }));
  return {
    id: text(source.id),
    name: text(source.name),
    title: text(source.title),
    venueName: text(source.venueName),
    rating: num(source.rating),
    yearsExperience: num(source.yearsExperience),
    bookingsLabel: text(source.bookingsLabel),
    commitmentPct: num(source.commitmentPct),
    specialtyId: text(source.specialtyId),
    services,
    reviews,
    imageUrl: optionalText(source.imageUrl),
  };
}

export function parseService(raw: unknown): BookingService | null {
  const source = (raw ?? {}) as Record<string, unknown>;
  if (!text(source.id)) return null;
  const packages: BookingPackage[] = list(source.packages).map((entry) => ({
    name: text(entry.name),
    description: text(entry.description),
    durationMin: num(entry.durationMin),
    priceEgp: num(entry.priceEgp),
  }));
  return {
    id: text(source.id),
    venueId: text(source.venueId),
    title: text(source.title),
    venueName: text(source.venueName),
    area: text(source.area),
    rating: num(source.rating),
    reviewCount: num(source.reviewCount),
    durationMin: num(source.durationMin),
    distanceKm: num(source.distanceKm),
    description: text(source.description),
    priceFrom: num(source.priceFrom),
    packages,
    specialistId: text(source.specialistId),
    specialistName: text(source.specialistName),
  };
}

/** A record that is not there answers null; anything else is a real failure. */
async function maybe<T>(work: () => Promise<unknown>, parse: (raw: unknown) => T | null): Promise<T | null> {
  try {
    return parse(await work());
  } catch (error) {
    if (error instanceof HttpError && (error.status === 404 || error.status === 403)) return null;
    throw error;
  }
}

export function createBookingCatalogRepository(transport: Transport): BookingCatalogRepository {
  return {
    home: async () => parseHome(await transport<unknown>('/booking-catalog/home')),
    venue: (id) =>
      maybe(() => transport<unknown>(`/booking-catalog/venues/${encodeURIComponent(id)}`), parseVenueDetail),
    specialist: (id) =>
      maybe(
        () => transport<unknown>(`/booking-catalog/specialists/${encodeURIComponent(id)}`),
        parseSpecialist,
      ),
    service: (id) =>
      maybe(() => transport<unknown>(`/booking-catalog/services/${encodeURIComponent(id)}`), parseService),
  };
}
