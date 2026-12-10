import { BoldShell } from '@/features/store-catalog/presentation/bold/BoldShell';
import { loadSitePalette } from '@/lib/site-record';
import { siteManifest } from '@/lib/manifest';

/**
 * The front page of a site whose manifest has no catalogue: the store's name
 * and nothing to sell. It exists so a site is never a 404 at its own root.
 */
export default async function SiteHomePage() {
  const name = siteManifest.site?.domain ?? siteManifest.appId;
  return (
    <BoldShell storeName={name} palette={await loadSitePalette()} marquee={[name]}>
      <section style={{ padding: '96px 24px', maxWidth: 720 }}>
        <h1 style={{ fontSize: 'var(--fs-display)', lineHeight: 1.1 }}>{name}</h1>
        <p style={{ marginTop: 16, fontSize: 'var(--fs-body)', color: 'var(--color-label)', lineHeight: 1.9 }}>
          الموقع ده مبني من غير كتالوج منتجات: المكوّن store_catalog مش مختار في manifest الموقع.
        </p>
      </section>
    </BoldShell>
  );
}
