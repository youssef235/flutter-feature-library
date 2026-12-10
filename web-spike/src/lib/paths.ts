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
  cart: hasComponent('store_cart') ? at('/cart/') : null,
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
