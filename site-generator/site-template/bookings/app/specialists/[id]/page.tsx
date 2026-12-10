import type { Metadata } from 'next';
import { notFound } from 'next/navigation';
import { BoldSpecialistPage } from '@/features/booking-catalog/presentation/bold/BoldSpecialistPage';
import { bookingIds, findSpecialist } from '@/lib/booking-source';
import { loadSitePalette } from '@/lib/site-record';

type Params = { id: string };

export const dynamicParams = false;

export async function generateStaticParams(): Promise<Params[]> {
  return (await bookingIds()).specialists.map((id) => ({ id }));
}

export async function generateMetadata({ params }: { params: Promise<Params> }): Promise<Metadata> {
  const { id } = await params;
  const specialist = await findSpecialist(id);
  return { title: specialist ? specialist.name : 'متخصص غير موجود' };
}

export default async function SpecialistPage({ params }: { params: Promise<Params> }) {
  const { id } = await params;
  const specialist = await findSpecialist(id);
  if (!specialist) notFound();
  return <BoldSpecialistPage specialist={specialist} palette={await loadSitePalette()} />;
}
