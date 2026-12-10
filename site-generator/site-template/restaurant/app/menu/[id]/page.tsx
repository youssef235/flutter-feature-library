import type { Metadata } from 'next';
import { notFound } from 'next/navigation';
import { BoldDishPage } from '@/features/restaurant-catalog/presentation/bold/BoldDishPage';
import { findMenuItem } from '@/features/restaurant-catalog/domain/menu';
import { loadMenu } from '@/lib/restaurant-source';
import { loadSitePalette } from '@/lib/site-record';

type Params = { id: string };

export const dynamicParams = false;

export async function generateStaticParams(): Promise<Params[]> {
  const menu = await loadMenu();
  return menu.items.map((item) => ({ id: item.id }));
}

export async function generateMetadata({ params }: { params: Promise<Params> }): Promise<Metadata> {
  const { id } = await params;
  const dish = findMenuItem(await loadMenu(), id);
  return { title: dish ? dish.name : 'صنف غير موجود' };
}

export default async function DishPage({ params }: { params: Promise<Params> }) {
  const { id } = await params;
  const menu = await loadMenu();
  const dish = findMenuItem(menu, id);
  if (!dish) notFound();
  return <BoldDishPage dish={dish} restaurant={menu.restaurant} palette={await loadSitePalette()} />;
}
