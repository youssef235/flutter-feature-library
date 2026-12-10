'use client';

import { useEffect, useState } from 'react';
import { BoldDishPage } from '@/features/restaurant-catalog/presentation/bold/BoldDishPage';
import { findMenuItem, type MenuItem, type Restaurant } from '@/features/restaurant-catalog/domain/menu';
import { browserMenu } from '@/lib/catalog';
import { builtPalette } from '@/lib/site-palette';
import { basePath, paths } from '@/lib/paths';

/**
 * A dish page for a dish this build never saw: the worker sends any
 * `/menu/<id>/` that has no page here, and this reads the id from the address
 * and asks the app's API. No rebuild, no redeploy.
 */

const palette = builtPalette();

function idFromAddress(): string {
  const path = window.location.pathname.replace(basePath, '').replace(/\/+$/, '');
  return decodeURIComponent(path.split('/').filter(Boolean).pop() ?? '');
}

export default function DishRuntimePage() {
  const [found, setFound] = useState<{ dish: MenuItem; restaurant: Restaurant } | null>(null);
  const [missing, setMissing] = useState(false);

  useEffect(() => {
    const id = idFromAddress();
    if (!id || id === 'view') {
      setMissing(true);
      return;
    }
    let active = true;
    browserMenu()
      .menu()
      .then((menu) => {
        const dish = findMenuItem(menu, id);
        if (!active) return;
        if (dish) setFound({ dish, restaurant: menu.restaurant });
        else setMissing(true);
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
      <main style={{ padding: '96px 24px' }}>
        <h1 style={{ fontSize: 28 }}>الصنف مش موجود</h1>
        <p style={{ marginTop: 12 }}>
          <a href={paths.home}>رجوع للمنيو</a>
        </p>
      </main>
    );
  }

  if (!found) {
    return (
      <main style={{ padding: '96px 24px' }}>
        <p>جارٍ تحميل الصنف…</p>
      </main>
    );
  }

  return <BoldDishPage dish={found.dish} restaurant={found.restaurant} palette={palette} />;
}
