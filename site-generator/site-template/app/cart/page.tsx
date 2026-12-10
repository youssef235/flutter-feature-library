import type { Metadata } from 'next';
import { SignInGate } from '@/components/bold/SignInGate';
import { BoldCartPage } from '@/features/store-cart/presentation/bold/BoldCartPage';
import { loadCatalog } from '@/lib/catalog-source';
import { loadSitePalette } from '@/lib/site-record';

export const metadata: Metadata = { title: 'السلة' };

/** The cart page. It exists because the manifest selected store_cart. */
export default async function SiteCartPage() {
  const catalog = await loadCatalog();
  const storeName = catalog.storeName || 'المتجر';
  const palette = await loadSitePalette();
  return (
    <SignInGate storeName={storeName} palette={palette} marquee={['السلة', 'توصيل', 'استلام من الفرع']}>
      <BoldCartPage storeName={storeName} palette={palette} />
    </SignInGate>
  );
}
