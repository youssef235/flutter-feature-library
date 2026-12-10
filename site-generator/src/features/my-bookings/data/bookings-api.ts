/**
 * Bookings' data layer: the app's own `GET /bookings/{userId}`. In the browser
 * the site asks for `/bookings/me` and its worker fills in the person's id, so
 * the page never names a user.
 */

import type { Transport } from '@/lib/http';
import { type BookingRecord, type BookingsRepository } from '../domain/booking-list';

const text = (value: unknown): string => (typeof value === 'string' ? value.trim() : '');
const num = (value: unknown, fallback = 0): number =>
  typeof value === 'number' && Number.isFinite(value) ? value : fallback;

function parseBooking(raw: unknown): BookingRecord {
  const source = (raw ?? {}) as Record<string, unknown>;
  return {
    id: text(source.id),
    serviceId: text(source.serviceId),
    serviceName: text(source.serviceName),
    specialistName: text(source.specialistName),
    venueName: text(source.venueName),
    dateId: text(source.dateId),
    dateLabel: text(source.dateLabel),
    timeLabel: text(source.timeLabel),
    period: text(source.period),
    durationMin: num(source.durationMin),
    priceEgp: num(source.priceEgp),
    paymentChoice: text(source.paymentChoice),
    payNowEgp: num(source.payNowEgp),
    remainingEgp: num(source.remainingEgp),
    status: text(source.status),
    number: text(source.number),
    address: text(source.address),
    reviewed: source.reviewed === true,
  };
}

export function parseBookings(raw: unknown): BookingRecord[] {
  const source = (raw ?? {}) as Record<string, unknown>;
  const rows = Array.isArray(source.bookings) ? source.bookings : Array.isArray(raw) ? raw : [];
  return rows.map(parseBooking).filter((booking) => booking.id !== '');
}

export function createBookingsRepository(transport: Transport, path = '/bookings/me'): BookingsRepository {
  return { mine: async () => parseBookings(await transport<unknown>(path)) };
}
