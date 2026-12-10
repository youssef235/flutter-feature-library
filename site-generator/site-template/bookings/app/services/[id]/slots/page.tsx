import type { Metadata } from 'next';
import { notFound } from 'next/navigation';
import { BoldSlotsPage } from '@/features/booking-flow/presentation/bold/BoldSlotsPage';
import { bookingIds, findService, loadAvailability } from '@/lib/booking-source';
import { loadSitePalette } from '@/lib/site-record';

type Params = { id: string };

export const dynamicParams = false;

export async function generateStaticParams(): Promise<Params[]> {
  return (await bookingIds()).services.map((id) => ({ id }));
}

export async function generateMetadata({ params }: { params: Promise<Params> }): Promise<Metadata> {
  const { id } = await params;
  const service = await findService(id);
  return { title: service ? `مواعيد ${service.title}` : 'مواعيد' };
}

export default async function SlotsPage({ params }: { params: Promise<Params> }) {
  const { id } = await params;
  const service = await findService(id);
  if (!service) notFound();
  return (
    <BoldSlotsPage
      service={service}
      availability={await loadAvailability(id)}
      palette={await loadSitePalette()}
    />
  );
}
