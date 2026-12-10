/**
 * Composition root for the store catalogue: the one place that decides which
 * transport the repository runs on. Everything else receives the port.
 */

import { createCartRepository } from '@/features/store-cart/data/store-cart-api';
import { createMenuRepository } from '@/features/restaurant-catalog/data/menu-api';
import { createOrdersRepository } from '@/features/restaurant-orders/data/orders-api';
import { createOrdersRepository as createStoreOrdersRepository } from '@/features/store-orders/data/orders-api';
import { createRestaurantCartRepository } from '@/features/restaurant-cart/data/restaurant-cart-api';
import { createStoreCatalogRepository } from '@/features/store-catalog/data/store-catalog-api';
import { createBookingCatalogRepository } from '@/features/booking-catalog/data/booking-api';
import { createAvailabilityRepository } from '@/features/booking-flow/data/availability-api';
import { createBookingsRepository } from '@/features/my-bookings/data/bookings-api';
import type { StoreCatalogRepository } from '@/features/store-catalog/domain/store-catalog-repository';
import { serverTransport } from './app-auth';
import { siteConfig } from './config';
import { createFetchTransport, type Transport } from './http';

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

/** The browser's transport for any app endpoint, through the site's own proxy. */
export function browserApi(): Transport {
  return createFetchTransport(siteConfig.browserApiPath, { cache: 'no-store' });
}

/** The menu in the browser: the restaurant's own endpoint, through the proxy. */
export function browserMenu() {
  return createMenuRepository(createFetchTransport(siteConfig.browserApiPath, { cache: 'no-store' }));
}

/** The restaurant cart in the browser: written whole, user id resolved by the proxy. */
export function browserRestaurantCart() {
  return createRestaurantCartRepository(
    createFetchTransport(siteConfig.browserApiPath, { cache: 'no-store' }),
  );
}

/** The orders screen in the browser. */
export function browserOrders() {
  return createOrdersRepository(
    createFetchTransport(siteConfig.browserApiPath, { cache: 'no-store' }),
  );
}

/** The cart in the browser: same app endpoints, user id resolved by the proxy. */
export function browserCart() {
  return createCartRepository(
    createFetchTransport(siteConfig.browserApiPath, { cache: 'no-store' }),
  );
}

/** The booking catalogue in the browser: the app's own endpoints, through the proxy. */
export function browserBooking() {
  return createBookingCatalogRepository(
    createFetchTransport(siteConfig.browserApiPath, { cache: 'no-store' }),
  );
}

/** One service's calendar in the browser. */
export function browserAvailability() {
  return createAvailabilityRepository(
    createFetchTransport(siteConfig.browserApiPath, { cache: 'no-store' }),
  );
}

/** The visitor's own bookings; `/bookings/me` is resolved to their id by the proxy. */
export function browserBookings() {
  return createBookingsRepository(createFetchTransport(siteConfig.browserApiPath, { cache: 'no-store' }));
}

/** The store's orders in the browser: the list, one order, and its rating. */
export function browserStoreOrders() {
  return createStoreOrdersRepository(
    createFetchTransport(siteConfig.browserApiPath, { cache: 'no-store' }),
  );
}
