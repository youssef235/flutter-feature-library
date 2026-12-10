/**
 * The wire shapes of `/api/v1/store/*` and the parsing that turns them into
 * domain entities. Nothing outside the data layer parses API JSON.
 */

import type { Category, Product, StoreHome } from '../domain/product';

const text = (value: unknown): string => (typeof value === 'string' ? value.trim() : '');
const number = (value: unknown, fallback = 0): number =>
  typeof value === 'number' && Number.isFinite(value) ? value : fallback;
const optionalNumber = (value: unknown): number | null =>
  typeof value === 'number' && Number.isFinite(value) ? value : null;
const list = (value: unknown): string[] =>
  Array.isArray(value) ? value.filter((item): item is string => typeof item === 'string') : [];

export function parseProduct(raw: unknown): Product {
  const source = (raw ?? {}) as Record<string, unknown>;
  const price = number(source.price);
  const oldPrice = optionalNumber(source.oldPrice);
  return {
    id: text(source.id),
    categoryId: text(source.categoryId),
    name: text(source.name),
    brand: text(source.brand),
    description: text(source.description),
    price,
    oldPrice,
    discountPercent:
      optionalNumber(source.discountPercent) ??
      (oldPrice && oldPrice > price ? Math.round(100 - (price / oldPrice) * 100) : null),
    rating: number(source.rating),
    ratingCount: number(source.ratingCount),
    soldCount: number(source.soldCount),
    isNew: source.isNew === true,
    sizes: list(source.sizes),
    colors: list(source.colors),
    imageUrl: text(source.imageUrl) || null,
  };
}

function parseCategory(raw: unknown): Category {
  const source = (raw ?? {}) as Record<string, unknown>;
  return {
    id: text(source.id),
    name: text(source.name),
    subtitle: text(source.subtitle),
    productCount: number(source.productCount),
    imageUrl: text(source.imageUrl) || null,
  };
}

export function parseStoreHome(raw: unknown): StoreHome {
  const source = (raw ?? {}) as Record<string, unknown>;
  return {
    storeName: text(source.storeName),
    categories: Array.isArray(source.categories) ? source.categories.map(parseCategory) : [],
    flashProducts: Array.isArray(source.flashProducts) ? source.flashProducts.map(parseProduct) : [],
    newProducts: Array.isArray(source.newProducts) ? source.newProducts.map(parseProduct) : [],
    featuredProducts: Array.isArray(source.featuredProducts) ? source.featuredProducts.map(parseProduct) : [],
  };
}

export function parseProductList(raw: unknown): Product[] {
  const source = (raw ?? {}) as Record<string, unknown>;
  return Array.isArray(source.products) ? source.products.map(parseProduct) : [];
}
