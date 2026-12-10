/**
 * The menu's data layer: the app's own `GET /catalog/menu`.
 *
 * The app asks with no restaurant id and the server picks the restaurant the
 * token belongs to; the site does the same, so neither can show the other's
 * menu.
 */

import type { Transport } from '@/lib/http';
import {
  emptyMenu,
  type MenuCategory,
  type MenuItem,
  type MenuOption,
  type MenuRepository,
  type RestaurantMenu,
} from '../domain/menu';

const text = (value: unknown): string => (typeof value === 'string' ? value.trim() : '');
const num = (value: unknown, fallback = 0): number =>
  typeof value === 'number' && Number.isFinite(value) ? value : fallback;
const optionalNum = (value: unknown): number | null =>
  typeof value === 'number' && Number.isFinite(value) ? value : null;

function parseOption(raw: unknown): MenuOption {
  const source = (raw ?? {}) as Record<string, unknown>;
  return { id: text(source.id), label: text(source.label), price: num(source.price) };
}

function parseItem(raw: unknown): MenuItem {
  const source = (raw ?? {}) as Record<string, unknown>;
  return {
    id: text(source.id),
    categoryId: text(source.categoryId),
    name: text(source.name),
    description: text(source.description),
    price: num(source.price),
    badge: text(source.badge),
    rating: optionalNum(source.rating),
    ratingCount: optionalNum(source.ratingCount),
    calories: optionalNum(source.calories),
    sizes: Array.isArray(source.sizes) ? source.sizes.map(parseOption) : [],
    extras: Array.isArray(source.extras) ? source.extras.map(parseOption) : [],
    imageUrl: text(source.imageUrl) || null,
  };
}

export function parseMenu(raw: unknown): RestaurantMenu {
  const source = (raw ?? {}) as Record<string, unknown>;
  const restaurant = (source.restaurant ?? {}) as Record<string, unknown>;
  if (!text(restaurant.id)) return emptyMenu;
  return {
    restaurant: {
      id: text(restaurant.id),
      name: text(restaurant.name),
      cuisines: text(restaurant.cuisines),
      rating: num(restaurant.rating),
      ratingCount: num(restaurant.ratingCount),
      deliveryTime: text(restaurant.deliveryTime),
      deliveryFee: num(restaurant.deliveryFee),
    },
    categories: Array.isArray(source.categories)
      ? source.categories.map((entry) => {
          const category = (entry ?? {}) as Record<string, unknown>;
          return { id: text(category.id), name: text(category.name) } as MenuCategory;
        })
      : [],
    items: Array.isArray(source.items) ? source.items.map(parseItem) : [],
  };
}

export function createMenuRepository(transport: Transport): MenuRepository {
  return {
    menu: async () => parseMenu(await transport<unknown>('/catalog/menu')),
  };
}
