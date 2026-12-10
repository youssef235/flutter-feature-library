/**
 * The restaurant cart's data layer: `GET|PUT /cart/{userId}` and the coupon
 * routes beside it. The browser asks for `/cart/me`; the site's proxy resolves
 * the user id, so the page never names a person.
 */

import type { Transport } from '@/lib/http';
import {
  emptyRestaurantCart,
  type RestaurantCart,
  type RestaurantCartLine,
  type RestaurantCartRepository,
} from '../domain/restaurant-cart';

const text = (value: unknown): string => (typeof value === 'string' ? value.trim() : '');
const num = (value: unknown, fallback = 0): number =>
  typeof value === 'number' && Number.isFinite(value) ? value : fallback;

function parseLine(raw: unknown): RestaurantCartLine {
  const source = (raw ?? {}) as Record<string, unknown>;
  return {
    itemId: text(source.itemId),
    itemName: text(source.itemName),
    sizeLabel: text(source.sizeLabel),
    extraLabels: Array.isArray(source.extraLabels) ? source.extraLabels.map(text).filter(Boolean) : [],
    quantity: num(source.quantity, 1),
    unitPrice: num(source.unitPrice),
  };
}

export function parseRestaurantCart(raw: unknown): RestaurantCart {
  const source = (raw ?? {}) as Record<string, unknown>;
  if (!Array.isArray(source.entries)) return emptyRestaurantCart;
  const coupon = source.coupon as Record<string, unknown> | null | undefined;
  return {
    entries: source.entries.map(parseLine),
    coupon:
      coupon && text(coupon.code)
        ? { code: text(coupon.code), percentOff: num(coupon.percentOff) }
        : null,
    subtotal: num(source.subtotal),
    discount: num(source.discount),
    serviceFee: num(source.serviceFee),
    shippingCost: num(source.shippingCost),
    needsCity: source.needsCity === true,
    total: num(source.total),
  };
}

/** The body `PUT /cart/{userId}` takes: the whole cart, exactly as the app sends it. */
export function cartBody(entries: RestaurantCartLine[], couponCode: string) {
  return {
    entries: entries.map((line) => ({
      itemId: line.itemId,
      itemName: line.itemName,
      sizeLabel: line.sizeLabel,
      extraLabels: line.extraLabels,
      quantity: line.quantity,
      unitPrice: line.unitPrice,
    })),
    ...(couponCode ? { couponCode } : {}),
  };
}

export function createRestaurantCartRepository(transport: Transport): RestaurantCartRepository {
  const read = async (): Promise<RestaurantCart> =>
    parseRestaurantCart(await transport<unknown>('/cart/me'));
  return {
    cart: read,
    save: async (entries, couponCode) =>
      parseRestaurantCart(
        await transport<unknown>('/cart/me', {
          method: 'PUT',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify(cartBody(entries, couponCode)),
        }),
      ),
    applyCoupon: async (code) =>
      parseRestaurantCart(
        await transport<unknown>('/cart/me/coupon', {
          method: 'POST',
          headers: { 'Content-Type': 'application/json' },
          body: JSON.stringify({ code }),
        }),
      ),
    removeCoupon: async () =>
      parseRestaurantCart(await transport<unknown>('/cart/me/coupon', { method: 'DELETE' })),
  };
}
