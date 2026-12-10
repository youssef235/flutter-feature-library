/**
 * The store catalogue's port. Presentation depends on this interface, never on
 * a transport, a URL or an HTTP client; the data layer implements it.
 */

import type { Category, Product, StoreHome } from './product';

export type StoreCatalogRepository = {
  home(): Promise<StoreHome>;
  product(id: string): Promise<Product>;
  productsInCategory(categoryId: string): Promise<Product[]>;
};

/** Other products from the same category, most-related first, excluding itself. */
export function relatedFrom(product: Product, pool: Product[], limit = 3): Product[] {
  return pool.filter((candidate) => candidate.id !== product.id).slice(0, limit);
}

/** The categories a store front shows, in the order the owner arranged them. */
export function orderedCategories(home: StoreHome): Category[] {
  return [...home.categories];
}
