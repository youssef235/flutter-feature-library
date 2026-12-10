import type { Metadata } from 'next';
import { BoldBookingHome } from '@/features/booking-catalog/presentation/bold/BoldBookingHome';
import { loadBookingHome } from '@/lib/booking-source';
import { loadSitePalette } from '@/lib/site-record';

export const metadata: Metadata = { title: 'الحجز' };

/** A booking front page. It exists because the manifest selected `booking_catalog`. */
export default async function BookingHomePage() {
  return <BoldBookingHome home={await loadBookingHome()} palette={await loadSitePalette()} />;
}
