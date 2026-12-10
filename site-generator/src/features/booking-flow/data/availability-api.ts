/** The calendar's data layer: `GET /bookings/availability/{serviceId}`. */

import type { Transport } from '@/lib/http';
import { emptyAvailability, type Availability, type AvailabilityRepository, type Day, type Slot } from '../domain/availability';

const text = (value: unknown): string => (typeof value === 'string' ? value.trim() : '');
const num = (value: unknown, fallback = 0): number =>
  typeof value === 'number' && Number.isFinite(value) ? value : fallback;
const list = (value: unknown): Record<string, unknown>[] =>
  Array.isArray(value) ? value.map((entry) => (entry ?? {}) as Record<string, unknown>) : [];

export function parseAvailability(raw: unknown): Availability {
  const source = (raw ?? {}) as Record<string, unknown>;
  const serviceId = text(source.serviceId);
  if (!serviceId) return emptyAvailability;
  const days: Day[] = list(source.days).map((entry) => {
    const slots: Slot[] = list(entry.slots).map((slot) => ({
      timeLabel: text(slot.timeLabel),
      period: text(slot.period),
      available: slot.available === true,
    }));
    return {
      dateId: text(entry.dateId),
      weekdayLabel: text(entry.weekdayLabel),
      dayNum: text(entry.dayNum),
      closed: entry.closed === true,
      availableCount: num(entry.availableCount, slots.filter((slot) => slot.available).length),
      slots,
    };
  });
  return {
    serviceId,
    monthLabel: text(source.monthLabel),
    weekdays: Array.isArray(source.weekdays) ? source.weekdays.map((day) => String(day)) : [],
    days,
    closedNote: text(source.closedNote),
  };
}

export function createAvailabilityRepository(transport: Transport): AvailabilityRepository {
  return {
    availability: async (serviceId) =>
      parseAvailability(
        await transport<unknown>(`/bookings/availability/${encodeURIComponent(serviceId)}`),
      ),
  };
}
