/**
 * The cart's data layer: the app's own `/api/v1/store-cart/{userId}` endpoints
 * plus the two lists checkout needs (cities, saved addresses) and the payment
 * labels the server offers. The browser asks for `/store-cart/me`,
 * `/addresses/me` and `/payments/me`; the site's proxy resolves the user id.
 */

import type { Transport } from '@/lib/http';
import {
  emptyCart,
  type Address,
  type Cart,
  type CartEntry,
  type CartQuery,
  type CartRepository,
  type CheckoutResult,
  type ShippingCity,
} from '../domain/cart';

const text = (value: unknown): string => (typeof value === 'string' ? value.trim() : '');
const number = (value: unknown, fallback = 0): number =>
  typeof value === 'number' && Number.isFinite(value) ? value : fallback;
const optionalNumber = (value: unknown): number | null =>
  typeof value === 'number' && Number.isFinite(value) ? value : null;

function parseEntry(raw: unknown): CartEntry {
  const source = (raw ?? {}) as Record<string, unknown>;
  const quantity = number(source.quantity);
  const unitPrice = number(source.unitPrice);
  return {
    id: text(source.id),
    productId: text(source.productId),
    name: text(source.name),
    sizeLabel: text(source.sizeLabel),
    colorLabel: text(source.colorLabel),
    unitPrice,
    oldUnitPrice: optionalNumber(source.oldUnitPrice),
    quantity,
    lineTotal: number(source.lineTotal, unitPrice * quantity),
    imageUrl: text(source.imageUrl) || null,
  };
}

function parseCity(raw: unknown): ShippingCity | null {
  const source = (raw ?? {}) as Record<string, unknown>;
  const id = text(source.id);
  if (!id) return null;
  return { id, name: text(source.name), price: number(source.price) };
}

/**
 * The server names an applied coupon `appliedCoupon` (a code, or an object
 * carrying one); older answers used `couponCode`. Both are read, so the page
 * shows the code the server actually holds.
 */
function couponCodeOf(source: Record<string, unknown>): string {
  const applied = source.appliedCoupon;
  if (typeof applied === 'string') return applied.trim();
  if (applied && typeof applied === 'object') {
    const entry = applied as Record<string, unknown>;
    return text(entry.code) || text(entry.couponCode);
  }
  return text(source.couponCode);
}

export function parseCart(raw: unknown): Cart {
  const source = (raw ?? {}) as Record<string, unknown>;
  if (!Array.isArray(source.entries)) return emptyCart;
  const entries = source.entries.map(parseEntry);
  return {
    entries,
    itemCount: entries.reduce((total, entry) => total + entry.quantity, 0),
    subtotal: number(source.subtotal),
    seasonDiscount: number(source.seasonDiscount),
    shippingMethod: source.shippingMethod === 'PICKUP' ? 'PICKUP' : 'DELIVERY',
    shippingCost: number(source.shippingCost),
    total: number(source.total),
    freeShippingThreshold: number(source.freeShippingThreshold, 5000),
    remainingForFreeShipping: number(source.remainingForFreeShipping),
    shippingCity: parseCity(source.shippingCity),
    needsCity: source.needsCity === true,
    shippingLabel: text(source.shippingLabel),
    couponCode: couponCodeOf(source),
    couponDiscount: number(source.couponDiscount),
  };
}

function parseCities(raw: unknown): ShippingCity[] {
  const source = (raw ?? {}) as Record<string, unknown>;
  const list = Array.isArray(source.cities) ? source.cities : [];
  return list.map(parseCity).filter((city): city is ShippingCity => city !== null);
}

function parseAddresses(raw: unknown): Address[] {
  const source = (raw ?? {}) as Record<string, unknown>;
  const list = Array.isArray(source.addresses) ? source.addresses : [];
  return list
    .map((item) => {
      const entry = (item ?? {}) as Record<string, unknown>;
      const id = text(entry.id);
      if (!id) return null;
      return {
        id,
        label: text(entry.label),
        details: text(entry.details),
        cityId: text(entry.cityId),
        cityName: text(entry.cityName),
      } satisfies Address;
    })
    .filter((address): address is Address => address !== null);
}

/**
 * The payment labels the server offers this user. An unreadable or empty
 * answer keeps the one method the app falls back to, never an invented card.
 */
function parsePaymentMethods(raw: unknown): string[] {
  const source = (raw ?? {}) as Record<string, unknown>;
  const list = Array.isArray(source.methods) ? source.methods : [];
  const labels = list
    .map((item) => {
      if (typeof item === 'string') return item.trim();
      const entry = (item ?? {}) as Record<string, unknown>;
      return text(entry.label) || text(entry.name) || text(entry.title);
    })
    .filter((label) => label.length > 0);
  return labels.length > 0 ? labels : ['الدفع عند الاستلام'];
}

export function parseCheckout(raw: unknown): CheckoutResult {
  const source = (raw ?? {}) as Record<string, unknown>;
  return {
    orderNumber: text(source.orderNumber),
    itemCount: number(source.itemCount),
    total: number(source.total),
    shippingMethod: source.shippingMethod === 'PICKUP' ? 'PICKUP' : 'DELIVERY',
    addressLabel: text(source.addressLabel),
    paymentLabel: text(source.paymentLabel),
    shippingCityName: text(source.shippingCity),
    shippingLabel: text(source.shippingLabel),
    etaLabel: text(source.etaLabel),
  };
}

function withQuery(path: string, query: CartQuery = {}): string {
  const params = new URLSearchParams();
  params.set('shipping', query.shipping ?? 'DELIVERY');
  if (query.cityId) params.set('city', query.cityId);
  return `${path}?${params.toString()}`;
}

export function createCartRepository(transport: Transport): CartRepository {
  const json = { 'Content-Type': 'application/json' };
  const cartPath = '/store-cart/me';
  const send = async (path: string, init: RequestInit): Promise<Cart> =>
    parseCart(await transport(path, init));

  return {
    cart: async (query) => parseCart(await transport(withQuery(cartPath, query))),
    add: async (input, query) =>
      send(withQuery(`${cartPath}/items`, query), { method: 'POST', headers: json, body: JSON.stringify(input) }),
    changeQuantity: async (entryId, quantity, query) =>
      send(withQuery(`${cartPath}/items/${encodeURIComponent(entryId)}`, query), {
        method: 'PATCH',
        headers: json,
        body: JSON.stringify({ quantity }),
      }),
    remove: async (entryId, query) =>
      send(withQuery(`${cartPath}/items/${encodeURIComponent(entryId)}`, query), { method: 'DELETE' }),
    applyCoupon: async (code, query) =>
      send(withQuery(`${cartPath}/coupon`, query), { method: 'POST', headers: json, body: JSON.stringify({ code }) }),
    removeCoupon: async (query) =>
      send(withQuery(`${cartPath}/coupon`, query), { method: 'DELETE' }),
    cities: async () => parseCities(await transport('/store-shipping/cities')),
    addresses: async () => parseAddresses(await transport('/addresses/me')),
    paymentMethods: async () => parsePaymentMethods(await transport('/payments/me/methods')),
    checkout: async (input) =>
      parseCheckout(
        await transport(`${cartPath}/checkout`, { method: 'POST', headers: json, body: JSON.stringify(input) }),
      ),
  };
}
