import type { Metadata } from 'next';
import { SignInGate } from '@/components/bold/SignInGate';
import { BoldBookingsPage } from '@/features/my-bookings/presentation/bold/BoldBookingsPage';
import { noBookings } from '@/features/my-bookings/domain/booking-list';
import { loadBookingHome } from '@/lib/booking-source';
import { loadSitePalette } from '@/lib/site-record';

export const metadata: Metadata = { title: 'حجوزاتي' };

/** The person's own bookings. It exists because the manifest selected `my_bookings`. */
export default async function BookingsPage() {
  const home = await loadBookingHome();
  const name = home.promo.title || 'الحجز';
  const palette = await loadSitePalette();
  return (
    <SignInGate storeName={name} palette={palette} marquee={['حجوزاتي', name]}>
      <BoldBookingsPage storeName={name} baked={noBookings} palette={palette} />
    </SignInGate>
  );
}
