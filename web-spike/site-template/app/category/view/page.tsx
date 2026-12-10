'use client';

import { useEffect, useState } from 'react';
import { BoldCategory } from '@/features/store-catalog/presentation/bold/BoldCategory';
import type { Category, Product } from '@/features/store-catalog/domain/product';
import { browserCatalog } from '@/lib/catalog';
import { builtPalette } from '@/lib/site-palette';
import { basePath, paths } from '@/lib/paths';

/** A category page for a category this build never saw; see product/view. */

const palette = builtPalette();

function idFromAddress(): string {
  const path = window.location.pathname.replace(basePath, '').replace(/\/+$/, '');
  return decodeURIComponent(path.split('/').filter(Boolean).pop() ?? '');
}

export default function CategoryRuntimePage() {
  const [found, setFound] = useState<{ category: Category; products: Product[]; siblings: Category[] } | null>(null);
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
      .home()
      .then(async (home) => {
        const category = home.categories.find((item) => item.id === id);
        if (!category) {
          if (active) setMissing(true);
          return;
        }
        const products = await catalog.productsInCategory(id).catch(() => [] as Product[]);
        if (active) {
          setFound({
            category,
            products,
            siblings: home.categories.filter((item) => item.id !== id),
          });
        }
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
        <h1 style={{ fontSize: 28 }}>القسم غير موجود</h1>
        <p style={{ marginTop: 12, color: 'var(--color-label)' }}>
          <a href={paths.home}>رجوع للمتجر</a>
        </p>
      </main>
    );
  }

  if (!found) {
    return (
      <main style={{ padding: '96px 24px', fontFamily: 'var(--font-plex-arabic)' }}>
        <p style={{ color: 'var(--color-label)' }}>جارٍ تحميل القسم…</p>
      </main>
    );
  }

  return (
    <BoldCategory
      storeName=""
      category={found.category}
      products={found.products}
      siblings={found.siblings}
      palette={palette}
    />
  );
}
