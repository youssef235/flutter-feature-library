import type { Metadata } from 'next';
import { BoldCartPage } from '@/features/store-cart/presentation/bold/BoldCartPage';
import { loadCatalog } from '@/lib/catalog-source';
import { loadSitePalette } from '@/lib/site-record';

export const metadata: Metadata = { title: 'السلة' };

/** The cart page. It exists because the manifest selected store_cart. */
export default async function SiteCartPage() {
  const catalog = await loadCatalog();
  return <BoldCartPage storeName={catalog.storeName || 'المتجر'} palette={await loadSitePalette()} />;
}
