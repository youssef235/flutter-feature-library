import type { Metadata } from 'next';
import { notFound } from 'next/navigation';
import { BoldVenuePage } from '@/features/booking-catalog/presentation/bold/BoldVenuePage';
import { bookingIds, findVenue } from '@/lib/booking-source';
import { loadSitePalette } from '@/lib/site-record';

type Params = { id: string };

export const dynamicParams = false;

export async function generateStaticParams(): Promise<Params[]> {
  return (await bookingIds()).venues.map((id) => ({ id }));
}

export async function generateMetadata({ params }: { params: Promise<Params> }): Promise<Metadata> {
  const { id } = await params;
  const detail = await findVenue(id);
  return { title: detail ? detail.venue.name : 'مكان غير موجود' };
}

export default async function VenuePage({ params }: { params: Promise<Params> }) {
  const { id } = await params;
  const detail = await findVenue(id);
  if (!detail) notFound();
  return <BoldVenuePage detail={detail} palette={await loadSitePalette()} />;
}
