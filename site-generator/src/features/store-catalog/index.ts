/**
 * Public surface of the store catalogue feature. Other features may import
 * the domain types and the repository port; nothing else crosses this line.
 */

export type { Category, Product, StoreHome } from './domain/product';
export type { StoreCatalogRepository } from './domain/store-catalog-repository';
export { relatedFrom } from './domain/store-catalog-repository';
export { createStoreCatalogRepository } from './data/store-catalog-api';
