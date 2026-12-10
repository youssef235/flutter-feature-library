'use client';

import { useEffect, useState } from 'react';
import { browserCatalog } from '@/lib/catalog';
import type { Product } from '../domain/product';

/**
 * Keeps a product page on the owner's current data.
 *
 * The page is built from the catalogue at build time, so it paints with real
 * content and no spinner. This then asks the same API the app asks, through
 * the site's same-origin proxy, and swaps in anything that changed — a price
 * the owner edited in the dashboard shows up without a rebuild. A failed call
 * leaves the built content in place: a stale page beats a broken one.
 */
export function useLiveProduct(initial: Product): Product {
  const [product, setProduct] = useState(initial);

  useEffect(() => {
    let active = true;

    browserCatalog()
      .product(initial.id)
      .then((fresh) => {
        // A 200 carrying junk must never replace a good product with a blank
        // one: only a record that identifies itself is accepted.
        if (active && fresh.id && fresh.name) setProduct(fresh);
      })
      .catch(() => {
        /* keep the built content */
      });

    return () => {
      active = false;
    };
  }, [initial.id]);

  return product;
}
