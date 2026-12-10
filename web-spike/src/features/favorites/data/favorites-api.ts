/** Favorites' data layer. The store and the restaurant keep their own routes,
 *  so the path is decided where the site is composed, never here. */

import type { Transport } from '@/lib/http';
import { type Favorite, type FavoritesRepository } from '../domain/favorite';

const text = (value: unknown): string => (typeof value === 'string' ? value.trim() : '');
const num = (value: unknown, fallback = 0): number =>
  typeof value === 'number' && Number.isFinite(value) ? value : fallback;

export function parseFavorites(raw: unknown): Favorite[] {
  const source = (raw ?? {}) as Record<string, unknown>;
  const rows = Array.isArray(source.favorites) ? source.favorites : Array.isArray(raw) ? raw : [];
  return rows
    .map((entry) => (entry ?? {}) as Record<string, unknown>)
    .map((entry) => ({
      itemId: text(entry.itemId),
      itemName: text(entry.itemName),
      price: num(entry.price),
      rating: num(entry.rating),
    }))
    .filter((entry) => entry.itemId !== '');
}

export function createFavoritesRepository(transport: Transport, path: string): FavoritesRepository {
  return { list: async () => parseFavorites(await transport<unknown>(path)) };
}
