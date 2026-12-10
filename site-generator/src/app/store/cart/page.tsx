import type { Metadata } from 'next';
import { BoldCartPage } from '@/features/store-cart/presentation/bold/BoldCartPage';
import { loadCatalog } from '@/lib/catalog-source';
import { loadSitePalette } from '@/lib/site-record';

export const metadata: Metadata = { title: 'السلة' };

export default async function StoreCartPage() {
  const catalog = await loadCatalog();
  return <BoldCartPage storeName={catalog.storeName || 'المتجر'} palette={await loadSitePalette()} />;
}
