/**
 * Build-time catalogue for the whole site.
 *
 * One pass over the app's own store API, cached for the build, so every page
 * is generated from the same snapshot and the number of API calls stays flat
 * as pages grow.
 *
 * A build never fails because the API is asleep: the live API is tried first,
 * and the committed snapshot answers when it does not. Every page then
 * refreshes itself from the API in the browser.
 */

import snapshot from '@/data/catalog-snapshot.json';
import type { Category, Product } from '@/features/store-catalog/domain/product';
import { relatedFrom } from '@/features/store-catalog/domain/store-catalog-repository';
import { serverCatalog } from './catalog';

export type Catalog = {
  storeName: string;
  categories: Array<{ category: Category; products: Product[] }>;
  products: Product[];
  /** The home page's flash block, as the API orders it. */
  flash?: Product[];
};

let cached: Promise<Catalog> | null = null;

async function fromApi(): Promise<Catalog> {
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

  return { storeName: home.storeName, categories, products, flash: home.flashProducts };
}

async function build(): Promise<Catalog> {
  try {
    const catalog = await fromApi();
    console.info('[catalog] built from the live API');
    return catalog;
  } catch (error) {
    console.warn(
      `[catalog] live API unavailable (${(error as Error).message}); building from the committed snapshot`,
    );
    return snapshot as unknown as Catalog;
  }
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
