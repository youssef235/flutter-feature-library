/**
 * The availability calendar as the site speaks about it: plain data and a port.
 * The wire shape is the app's own (`/bookings/availability/{serviceId}`).
 */

export type Slot = { timeLabel: string; period: string; available: boolean };

export type Day = {
  dateId: string;
  weekdayLabel: string;
  dayNum: string;
  closed: boolean;
  availableCount: number;
  slots: Slot[];
};

export type Availability = {
  serviceId: string;
  monthLabel: string;
  weekdays: string[];
  days: Day[];
  closedNote: string;
};

export const emptyAvailability: Availability = {
  serviceId: '',
  monthLabel: '',
  weekdays: [],
  days: [],
  closedNote: '',
};

export function periodLabel(period: string): string {
  if (period === 'night') return 'بليل';
  if (period === 'morning') return 'الصبح';
  return period;
}

/** The first day that has a bookable slot, or the first day the calendar has. */
export function openingDay(availability: Availability): Day | null {
  const open = availability.days.find((day) => !day.closed && day.slots.some((slot) => slot.available));
  return open ?? availability.days[0] ?? null;
}

export type AvailabilityRepository = { availability(serviceId: string): Promise<Availability> };
