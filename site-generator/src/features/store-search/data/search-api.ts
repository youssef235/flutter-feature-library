/**
 * Search's data layer: `GET /api/v1/store/search?q=` — the same route the
 * Flutter app searches with, app-only, app tokens allowed. The answer is a
 * product list in the shape the category route already returns, so it is
 * parsed by the same parser and drawn by the same card.
 */

import type { Transport } from '@/lib/http';
import { parseProductList } from '@/features/store-catalog/data/model';
import type { Product } from '@/features/store-catalog/domain/product';
import type { SearchRepository } from '../domain/search';

export function createSearchRepository(transport: Transport): SearchRepository {
  return {
    search: async (query: string): Promise<Product[]> => {
      const trimmed = query.trim();
      // Nothing typed is nothing to ask: the page shows its own prompt instead
      // of asking the store a question with no words in it.
      if (trimmed === '') return [];
      return parseProductList(await transport(`/store/search?q=${encodeURIComponent(trimmed)}`));
    },
  };
}
