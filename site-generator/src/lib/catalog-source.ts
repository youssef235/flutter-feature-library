/**
 * Build-time catalogue for the whole site.
 *
 * One pass over the app's own store API, cached for the build, so every page
 * is generated from the same snapshot and the number of API calls stays flat
 * as pages grow.
 *
 * A build never fails because the API is asleep, and it never ships the
 * committed fixture as content: if the API does not answer, the build goes out
 * with no baked catalogue and every page fills itself from the API in the
 * browser. The snapshot answers only when `BANNA_CATALOG=fixture`, which is a
 * development build, not a site.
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
  // One category at a time: the API caps concurrent site requests per app, and
  // a build that fired every category at once would be the thing that hit it.
  const categories: Array<{ category: Category; products: Product[] }> = [];
  for (const category of home.categories) {
    categories.push({ category, products: await store.productsInCategory(category.id) });
  }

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

/** What a build with no API answer ships: no baked content, filled at runtime. */
const empty: Catalog = { storeName: '', categories: [], products: [], flash: [] };

async function build(): Promise<Catalog> {
  if (process.env.BANNA_CATALOG === 'none') {
    console.info('[catalog] no catalogue baked: every page fills from the API in the browser');
    return empty;
  }
  if (process.env.BANNA_CATALOG === 'fixture') {
    console.info('[catalog] building from the committed fixture (development build)');
    return snapshot as unknown as Catalog;
  }
  try {
    const catalog = await fromApi();
    console.info('[catalog] built from the live API');
    return catalog;
  } catch (error) {
    console.warn(
      `[catalog] API did not answer (${(error as Error).message}); no catalogue baked into this build, pages fill from the API in the browser`,
    );
    return empty;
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
