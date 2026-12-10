/**
 * The store catalogue's data layer: the same `/api/v1/store/*` endpoints the
 * Flutter app calls, behind the domain port. The transport is supplied by the
 * caller, so the same repository runs on the server (app token attached) and
 * in the browser (through the site's same-origin proxy).
 */

import type { Transport } from '@/lib/http';
import type { StoreCatalogRepository } from '../domain/store-catalog-repository';
import { parseProduct, parseProductList, parseStoreHome } from './model';

export function createStoreCatalogRepository(transport: Transport): StoreCatalogRepository {
  return {
    home: async () => parseStoreHome(await transport('/store/home')),
    product: async (id) => parseProduct(await transport(`/store/products/${encodeURIComponent(id)}`)),
    productsInCategory: async (categoryId) =>
      parseProductList(await transport(`/store/categories/${encodeURIComponent(categoryId)}/products`)),
  };
}
