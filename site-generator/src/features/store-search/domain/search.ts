/**
 * Search as the site speaks about it: the words the reader typed and the
 * products the store answered with. Plain data, no transport, no framework.
 */

import type { Product } from '@/features/store-catalog/domain/product';

/** The port the data layer fills and the presentation reads. */
export type SearchRepository = {
  /** The products this store's search answers with. An empty query is no call. */
  search: (query: string) => Promise<Product[]>;
};
