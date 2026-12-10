import type { Metadata } from 'next';
import { SignInGate } from '@/components/bold/SignInGate';
import { BoldHome } from '@/features/store-catalog/presentation/bold/BoldHome';
import { loadCatalog } from '@/lib/catalog-source';
import { loadSitePalette } from '@/lib/site-record';

export const metadata: Metadata = { title: 'المتجر' };

/** The site's front page. It exists because the manifest selected the catalogue. */
export default async function SiteHomePage() {
  const catalog = await loadCatalog();
  const storeName = catalog.storeName || 'المتجر';
  const palette = await loadSitePalette();
  const categories = catalog.categories.map((entry) => entry.category);
  return (
    <SignInGate
      storeName={storeName}
      palette={palette}
      marquee={[storeName, ...categories.map((category) => category.name)]}
    >
      <BoldHome storeName={storeName} categories={categories} flash={catalog.flash ?? []} palette={palette} />
    </SignInGate>
  );
}
