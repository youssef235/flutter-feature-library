/**
 * Build-time catalogue for the whole site.
 *
 * One pass over the app's own store API, cached for the build, so every page
 * is generated from the same snapshot and the number of API calls stays flat
 * as pages grow.
 */

import type { Category, Product } from '@/features/store-catalog/domain/product';
import { relatedFrom } from '@/features/store-catalog/domain/store-catalog-repository';
import { serverCatalog } from './catalog';

export type Catalog = {
  storeName: string;
  categories: Array<{ category: Category; products: Product[] }>;
  products: Product[];
};

let cached: Promise<Catalog> | null = null;

async function build(): Promise<Catalog> {
  const store = serverCatalog();
  const home = await store.home();
  const categories = await Promise.all(
    home.categories.map(async (category) => ({
      category,
      products: await store.productsInCategory(category.id),
    })),
  );

  const products: Product[] = [];
  const seen = new Set<string>();
  for (const entry of categories) {
    for (const product of entry.products) {
      if (seen.has(product.id)) continue;
      seen.add(product.id);
      products.push(product);
    }
  }
  for (const product of home.flashProducts) {
    if (seen.has(product.id)) continue;
    seen.add(product.id);
    products.push(product);
  }

  return { storeName: home.storeName, categories, products };
}

export function loadCatalog(): Promise<Catalog> {
  cached ??= build();
  return cached;
}

export async function findProduct(id: string): Promise<Product | null> {
  const catalog = await loadCatalog();
  return catalog.products.find((product) => product.id === id) ?? null;
}

export async function relatedProducts(product: Product, limit = 3): Promise<Product[]> {
  const catalog = await loadCatalog();
  const sameCategory = catalog.categories.find((entry) => entry.category.id === product.categoryId);
  return relatedFrom(product, sameCategory?.products ?? catalog.products, limit);
}
