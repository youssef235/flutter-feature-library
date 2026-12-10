/**
 * Composition root for the store catalogue: the one place that decides which
 * transport the repository runs on. Everything else receives the port.
 */

import { createStoreCatalogRepository } from '@/features/store-catalog/data/store-catalog-api';
import type { StoreCatalogRepository } from '@/features/store-catalog/domain/store-catalog-repository';
import { serverTransport } from './app-auth';
import { siteConfig } from './config';
import { createFetchTransport } from './http';

/** Build time: the app token is attached on the server. */
export function serverCatalog(): StoreCatalogRepository {
  return createStoreCatalogRepository(serverTransport());
}

/** In the browser: same endpoints, through the site's own `/api` proxy. */
export function browserCatalog(): StoreCatalogRepository {
  return createStoreCatalogRepository(
    createFetchTransport(siteConfig.browserApiPath, { cache: 'no-store' }),
  );
}
