import type { Metadata } from 'next';
import { BoldSearchPage } from '@/features/store-search/presentation/bold/BoldSearchPage';
import { loadCatalog } from '@/lib/catalog-source';
import { loadSitePalette } from '@/lib/site-record';

export const metadata: Metadata = { title: 'بحث' };

/**
 * The search page. It exists because the manifest selected store_search, and
 * it is static: the query is read from the address in the browser, so one page
 * serves every search without a server behind it.
 */
export default async function SiteSearchPage() {
  const catalog = await loadCatalog();
  return (
    <BoldSearchPage
      storeName={catalog.storeName || 'المتجر'}
      palette={await loadSitePalette()}
    />
  );
}
