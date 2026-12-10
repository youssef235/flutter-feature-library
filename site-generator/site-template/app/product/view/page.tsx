'use client';

import { useEffect, useState } from 'react';
import { BoldProduct } from '@/features/store-catalog/presentation/bold/BoldProduct';
import { relatedFrom } from '@/features/store-catalog/domain/store-catalog-repository';
import type { Product } from '@/features/store-catalog/domain/product';
import { browserCatalog } from '@/lib/catalog';
import { builtPalette } from '@/lib/site-palette';
import { basePath, paths } from '@/lib/paths';

/**
 * A product page for a product this build never saw.
 *
 * The site is static, so a product added after the build has no page of its
 * own. The site's worker sends any `/product/<id>/` that has no page here, and
 * this page reads the id from the address and asks the app's API for it. No
 * rebuild, no redeploy.
 */

const palette = builtPalette();

function idFromAddress(): string {
  const path = window.location.pathname.replace(basePath, '').replace(/\/+$/, '');
  return decodeURIComponent(path.split('/').filter(Boolean).pop() ?? '');
}

export default function ProductRuntimePage() {
  const [found, setFound] = useState<{ product: Product; related: Product[] } | null>(null);
  const [missing, setMissing] = useState(false);

  useEffect(() => {
    const id = idFromAddress();
    if (!id || id === 'view') {
      setMissing(true);
      return;
    }
    let active = true;
    const catalog = browserCatalog();
    catalog
      .product(id)
      .then(async (product) => {
        const pool = await catalog.productsInCategory(product.categoryId).catch(() => [] as Product[]);
        if (active) setFound({ product, related: relatedFrom(product, pool, 3) });
      })
      .catch(() => {
        if (active) setMissing(true);
      });
    return () => {
      active = false;
    };
  }, []);

  if (missing) {
    return (
      <main style={{ padding: '96px 24px', fontFamily: 'var(--font-plex-arabic)' }}>
        <h1 style={{ fontSize: 28 }}>المنتج غير موجود</h1>
        <p style={{ marginTop: 12, color: 'var(--color-label)' }}>
          <a href={paths.home}>رجوع للمتجر</a>
        </p>
      </main>
    );
  }

  if (!found) {
    return (
      <main style={{ padding: '96px 24px', fontFamily: 'var(--font-plex-arabic)' }}>
        <p style={{ color: 'var(--color-label)' }}>جارٍ تحميل المنتج…</p>
      </main>
    );
  }

  return (
    <BoldProduct
      product={found.product}
      related={found.related}
      storeName={found.product.brand || ''}
      palette={palette}
      links={{ cart: paths.cart ?? undefined, productPrefix: paths.productPrefix }}
      footerLeft={found.product.brand || ''}
    />
  );
}
