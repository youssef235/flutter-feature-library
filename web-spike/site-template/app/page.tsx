import type { Metadata } from 'next';
import { BoldHome } from '@/features/store-catalog/presentation/bold/BoldHome';
import { loadCatalog } from '@/lib/catalog-source';
import { loadSitePalette } from '@/lib/site-record';

export const metadata: Metadata = { title: 'المتجر' };

/**
 * The site's front page. It exists because the manifest selected the catalogue.
 *
 * A website is browsable: the catalogue is read anonymously, and only the
 * customer's own things (cart, account, orders) ask for a sign-in.
 */
export default async function SiteHomePage() {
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
