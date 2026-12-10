/**
 * One person's bookings, as the site speaks about them: plain data and a port.
 * The wire shape is the app's own (`GET /bookings/{userId}`).
 */

export type BookingRecord = {
  id: string;
  serviceId: string;
  serviceName: string;
  specialistName: string;
  venueName: string;
  dateId: string;
  dateLabel: string;
  timeLabel: string;
  period: string;
  durationMin: number;
  priceEgp: number;
  paymentChoice: string;
  payNowEgp: number;
  remainingEgp: number;
  status: string;
  number: string;
  address: string;
  reviewed: boolean;
};

export const noBookings: BookingRecord[] = [];

/** The status the app shows, in the site's words. */
export function statusLabel(status: string): string {
  const key = status.toLowerCase();
  if (key === 'confirmed' || key === 'booked') return 'مؤكد';
  if (key === 'pending') return 'في انتظار التأكيد';
  if (key === 'completed') return 'خلص';
  if (key === 'cancelled' || key === 'canceled') return 'ملغي';
  return status;
}

/** How the person pays, in the site's words. */
export function paymentLabel(choice: string): string {
  const key = choice.toLowerCase();
  if (key === 'full' || key === 'pay_now') return 'الدفع كامل دلوقتي';
  if (key === 'deposit' || key === 'part') return 'عربون دلوقتي والباقي في المكان';
  if (key === 'venue' || key === 'on_arrival') return 'الدفع في المكان';
  return choice;
}

export type BookingsRepository = { mine(): Promise<BookingRecord[]> };
