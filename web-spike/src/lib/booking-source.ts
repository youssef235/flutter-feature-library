/**
 * Build-time booking catalogue, for the pages a static export can prerender.
 *
 * One read, cached for the build, exactly like the store catalogue: if the API
 * does not answer the build still succeeds and every page fills itself from the
 * API in the browser.
 */

import snapshot from '@/data/booking-snapshot.json';
import { createBookingCatalogRepository } from '@/features/booking-catalog/data/booking-api';
import { createAvailabilityRepository } from '@/features/booking-flow/data/availability-api';
import {
  emptyHome,
  type BookingHome,
  type BookingService,
  type BookingSpecialist,
  type BookingVenueDetail,
} from '@/features/booking-catalog/domain/booking';
import { emptyAvailability, type Availability } from '@/features/booking-flow/domain/availability';
import { serverTransport } from './app-auth';

type Snapshot = {
  home: BookingHome;
  venues: Record<string, BookingVenueDetail>;
  specialists: Record<string, BookingSpecialist>;
  services: Record<string, BookingService>;
  availability: Record<string, Availability>;
};

const fixture = snapshot as unknown as Snapshot;

type Loaded = {
  home: BookingHome;
  venues: BookingVenueDetail[];
  specialists: BookingSpecialist[];
  services: BookingService[];
  availability: Record<string, Availability>;
};

let cached: Promise<Loaded> | null = null;

function fromFixture(): Loaded {
  return {
    home: fixture.home,
    venues: Object.values(fixture.venues),
    specialists: Object.values(fixture.specialists),
    services: Object.values(fixture.services),
    availability: fixture.availability,
  };
}

async function fromApi(): Promise<Loaded> {
  const catalog = createBookingCatalogRepository(serverTransport());
  const home = await catalog.home();
  const venues = (
    await Promise.all(home.nearbyVenues.map((venue) => catalog.venue(venue.id).catch(() => null)))
  ).filter((entry): entry is BookingVenueDetail => entry !== null);
  const specialists = (
    await Promise.all(
      home.featuredSpecialists.map((card) => catalog.specialist(card.id).catch(() => null)),
    )
  ).filter((entry): entry is BookingSpecialist => entry !== null);
  const services = (
    await Promise.all(
      venues.flatMap((venue) =>
        venue.services.map((service) => catalog.service(service.id).catch(() => null)),
      ),
    )
  ).filter((entry): entry is BookingService => entry !== null);
  return { home, venues, specialists, services, availability: {} };
}

async function load(): Promise<Loaded> {
  if (process.env.BANNA_CATALOG === 'none') {
    return { home: emptyHome, venues: [], specialists: [], services: [], availability: {} };
  }
  if (process.env.BANNA_CATALOG === 'fixture') {
    console.info('[booking] building from the committed booking fixture (development build)');
    return fromFixture();
  }
  try {
    return await fromApi();
  } catch (error) {
    console.warn(`[booking] API did not answer (${(error as Error).message}); pages fill in the browser`);
    return { home: emptyHome, venues: [], specialists: [], services: [], availability: {} };
  }
}

export function loadBooking(): Promise<Loaded> {
  if (!cached) cached = load();
  return cached;
}

export async function loadBookingHome(): Promise<BookingHome> {
  return (await loadBooking()).home;
}

export async function findVenue(id: string): Promise<BookingVenueDetail | null> {
  return (await loadBooking()).venues.find((entry) => entry.venue.id === id) ?? null;
}

export async function findSpecialist(id: string): Promise<BookingSpecialist | null> {
  return (await loadBooking()).specialists.find((entry) => entry.id === id) ?? null;
}

export async function findService(id: string): Promise<BookingService | null> {
  return (await loadBooking()).services.find((entry) => entry.id === id) ?? null;
}

export async function loadAvailability(serviceId: string): Promise<Availability> {
  const loaded = await loadBooking();
  const baked = loaded.availability[serviceId];
  if (baked) return baked;
  if (process.env.BANNA_CATALOG !== 'live') return emptyAvailability;
  try {
    return await createAvailabilityRepository(serverTransport()).availability(serviceId);
  } catch {
    return emptyAvailability;
  }
}

export async function bookingIds(): Promise<{ venues: string[]; specialists: string[]; services: string[] }> {
  const loaded = await loadBooking();
  return {
    venues: loaded.venues.map((entry) => entry.venue.id),
    specialists: loaded.specialists.map((entry) => entry.id),
    services: loaded.services.map((entry) => entry.id),
  };
}
