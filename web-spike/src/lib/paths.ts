/**
 * Every link the site renders, in one place, derived from the manifest.
 *
 * A route that belongs to a component the site does not have resolves to
 * `null`, and the components that would link there leave the link out. That is
 * the whole mechanism behind "no component, no route": the generator does not
 * write the route file, and nothing on the site points at it.
 */

import { hasComponent, siteManifest } from './manifest';

const raw = siteManifest.site?.basePath ?? '';
/** '' for a site at the root, '/store' for the experiment site. */
export const basePath = raw === '/' ? '' : raw.replace(/\/+$/, '');

const at = (path: string) => `${basePath}${path}`;

export const paths = {
  home: at('/'),
  category: (id: string) => at(`/category/${encodeURIComponent(id)}/`),
  product: (id: string) => at(`/product/${encodeURIComponent(id)}/`),
  /** Where product cards send a visitor when the page does not override it. */
  productPrefix: at('/product/'),
  /** Both carts: the store's and the restaurant's are the same page. */
  cart: hasComponent('store_cart') || hasComponent('cart') ? at('/cart/') : null,
  /** A dish's own page. */
  menuItem: hasComponent('catalog') || hasComponent('restaurant_catalog')
    ? (id: string) => at(`/menu/${encodeURIComponent(id)}/`)
    : null,
  menuItemPrefix: hasComponent('catalog') || hasComponent('restaurant_catalog') ? at('/menu/') : null,
  /** Order history, whichever template's orders component the app selected. */
  orders: hasComponent('orders') || hasComponent('store_orders') ? at('/orders/') : null,
  /** Booking: a venue, a specialist, a service, its calendar, the person's own. */
  venue: hasComponent('booking_catalog') ? (id: string) => at(`/venues/${encodeURIComponent(id)}/`) : null,
  specialist: hasComponent('booking_catalog')
    ? (id: string) => at(`/specialists/${encodeURIComponent(id)}/`)
    : null,
  service:
    hasComponent('booking_catalog') || hasComponent('booking_flow')
      ? (id: string) => at(`/services/${encodeURIComponent(id)}/`)
      : null,
  serviceSlots: hasComponent('booking_flow')
    ? (id: string) => at(`/services/${encodeURIComponent(id)}/slots/`)
    : null,
  bookings: hasComponent('my_bookings') ? at('/bookings/') : null,
  /** The person's own pages: saved items, points, the shop's inbox, coupons. */
  favorites: hasComponent('favorites') || hasComponent('store_favorites') ? at('/favorites/') : null,
  loyalty: hasComponent('loyalty') ? at('/loyalty/') : null,
  support: hasComponent('support') || hasComponent('store_support') ? at('/support/') : null,
  /** Only `store_coupons` has a route an app token may use. */
  coupons: hasComponent('store_coupons') ? at('/coupons/') : null,
  /** The store's search: the field in the bar and the page its results live on. */
  search: hasComponent('store_search') ? at('/search/') : null,
  /** One store order, opened from the list. */
  order: hasComponent('store_orders')
    ? (number: string) => at(`/orders/${encodeURIComponent(number)}/`)
    : null,
  /** Checkout is store_payment's route, not the cart's. */
  checkout: hasComponent('store_payment') ? at('/checkout/') : null,
  signIn: hasComponent('auth') ? at('/sign-in/') : null,
  signUp: hasComponent('auth') ? at('/sign-up/') : null,
  signOut: hasComponent('auth') ? at('/sign-out/') : null,
  account: hasComponent('profile') ? at('/account/') : null,
  settings: hasComponent('settings') ? at('/account/settings/') : null,
  addresses: hasComponent('addresses') ? at('/account/addresses/') : null,
  /** The experiment site's design screens; absent from a generated site. */
  designs: siteManifest.site?.designs ? '/designs/' : null,
};
