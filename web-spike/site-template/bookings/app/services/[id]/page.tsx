import type { Metadata } from 'next';
import { notFound } from 'next/navigation';
import { BoldServicePage } from '@/features/booking-flow/presentation/bold/BoldServicePage';
import { bookingIds, findService } from '@/lib/booking-source';
import { loadSitePalette } from '@/lib/site-record';

type Params = { id: string };

export const dynamicParams = false;

export async function generateStaticParams(): Promise<Params[]> {
  return (await bookingIds()).services.map((id) => ({ id }));
}

export async function generateMetadata({ params }: { params: Promise<Params> }): Promise<Metadata> {
  const { id } = await params;
  const service = await findService(id);
  return { title: service ? service.title : 'خدمة غير موجودة' };
}

export default async function ServicePage({ params }: { params: Promise<Params> }) {
  const { id } = await params;
  const service = await findService(id);
  if (!service) notFound();
  return <BoldServicePage service={service} palette={await loadSitePalette()} />;
}
