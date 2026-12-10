/**
 * The store catalogue's data layer: the same `/api/v1/store/*` endpoints the
 * Flutter app calls, behind the domain port. The transport is supplied by the
 * caller, so the same repository runs on the server (app token attached) and
 * in the browser (through the site's same-origin proxy).
 */

import type { Transport } from '@/lib/http';
import type { StoreCatalogRepository } from '../domain/store-catalog-repository';
import { parseProduct, parseProductList, parseStoreHome } from './model';

/**
 * A 200 that does not identify a product is not a product. The wire parser is
 * lenient by design (it fills defaults), so the data layer owns this rule: an
 * unidentified record is treated as unavailable, and the caller keeps whatever
 * it already had instead of swapping in a blank page.
 */
function identified(product: ReturnType<typeof parseProduct>): ReturnType<typeof parseProduct> {
  if (!product.id || !product.name) {
    throw new Error('store product response carried no id or name');
  }
  return product;
}

export function createStoreCatalogRepository(transport: Transport): StoreCatalogRepository {
  return {
    home: async () => parseStoreHome(await transport('/store/home')),
    product: async (id) => identified(parseProduct(await transport(`/store/products/${encodeURIComponent(id)}`))),
    productsInCategory: async (categoryId) =>
      parseProductList(await transport(`/store/categories/${encodeURIComponent(categoryId)}/products`)),
  };
}
