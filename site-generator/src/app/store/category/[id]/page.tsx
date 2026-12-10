import type { Metadata } from 'next';
import { notFound } from 'next/navigation';
import { BoldCategory } from '@/features/store-catalog/presentation/bold/BoldCategory';
import { loadCatalog } from '@/lib/catalog-source';
import { loadSitePalette } from '@/lib/site-record';

type Params = { id: string };

export const dynamicParams = false;

export async function generateStaticParams(): Promise<Params[]> {
  const catalog = await loadCatalog();
  return catalog.categories.map((entry) => ({ id: entry.category.id }));
}

export async function generateMetadata({ params }: { params: Promise<Params> }): Promise<Metadata> {
  const { id } = await params;
  const catalog = await loadCatalog();
  const entry = catalog.categories.find((item) => item.category.id === id);
  return { title: entry ? entry.category.name : 'قسم غير موجود' };
}

export default async function StoreCategoryPage({ params }: { params: Promise<Params> }) {
  const { id } = await params;
  const catalog = await loadCatalog();
  const entry = catalog.categories.find((item) => item.category.id === id);
  if (!entry) notFound();
  return (
    <BoldCategory
      storeName={catalog.storeName || 'المتجر'}
      category={entry.category}
      products={entry.products}
      siblings={catalog.categories
        .map((item) => item.category)
        .filter((item) => item.id !== entry.category.id)}
      palette={await loadSitePalette()}
    />
  );
}
