import type { Metadata } from 'next';
import { BoldCheckoutPage } from '@/features/store-cart/presentation/bold/BoldCheckoutPage';
import { loadCatalog } from '@/lib/catalog-source';
import { loadSitePalette } from '@/lib/site-record';

export const metadata: Metadata = { title: 'إتمام الشراء' };

/** The checkout page. It exists because the manifest selected store_checkout. */
export default async function SiteCheckoutPage() {
  const catalog = await loadCatalog();
  return <BoldCheckoutPage storeName={catalog.storeName || 'المتجر'} palette={await loadSitePalette()} />;
}
