import type { Metadata } from 'next';
import { BoldHome } from '@/features/store-catalog/presentation/bold/BoldHome';
import { loadCatalog } from '@/lib/catalog-source';
import { loadSitePalette } from '@/lib/site-record';

export const metadata: Metadata = { title: 'المتجر' };

export default async function StoreHomePage() {
  const catalog = await loadCatalog();
  return (
    <BoldHome
      storeName={catalog.storeName || 'المتجر'}
      categories={catalog.categories.map((entry) => entry.category)}
      flash={catalog.flash ?? []}
      products={catalog.products}
      palette={await loadSitePalette()}
    />
  );
}
