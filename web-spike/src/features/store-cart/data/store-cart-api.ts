/**
 * The cart's data layer: the app's own `/api/v1/store-cart/{userId}` endpoints,
 * with the user id resolved server-side. The browser asks for `/store-cart/me`.
 */

import type { Transport } from '@/lib/http';
import { emptyCart, type Cart, type CartEntry, type CartRepository } from '../domain/cart';

const text = (value: unknown): string => (typeof value === 'string' ? value.trim() : '');
const number = (value: unknown): number => (typeof value === 'number' && Number.isFinite(value) ? value : 0);
const optionalNumber = (value: unknown): number | null =>
  typeof value === 'number' && Number.isFinite(value) ? value : null;

function parseEntry(raw: unknown): CartEntry {
  const source = (raw ?? {}) as Record<string, unknown>;
  return {
    id: text(source.id),
    productId: text(source.productId),
    name: text(source.name),
    sizeLabel: text(source.sizeLabel),
    colorLabel: text(source.colorLabel),
    unitPrice: number(source.unitPrice),
    oldUnitPrice: optionalNumber(source.oldUnitPrice),
    quantity: number(source.quantity),
    lineTotal: number(source.lineTotal),
    imageUrl: text(source.imageUrl) || null,
  };
}

export function parseCart(raw: unknown): Cart {
  const source = (raw ?? {}) as Record<string, unknown>;
  if (!Array.isArray(source.entries)) return emptyCart;
  return {
    entries: source.entries.map(parseEntry),
    itemCount: number(source.itemCount),
    subtotal: number(source.subtotal),
    shippingCost: number(source.shippingCost),
    total: number(source.total),
  };
}

export function createCartRepository(transport: Transport): CartRepository {
  const json = { 'Content-Type': 'application/json' };
  return {
    cart: async () => parseCart(await transport('/store-cart/me')),
    add: async (input) =>
      parseCart(
        await transport('/store-cart/me/items', { method: 'POST', headers: json, body: JSON.stringify(input) }),
      ),
    changeQuantity: async (entryId, quantity) =>
      parseCart(
        await transport(`/store-cart/me/items/${encodeURIComponent(entryId)}`, {
          method: 'PATCH',
          headers: json,
          body: JSON.stringify({ quantity }),
        }),
      ),
    remove: async (entryId) =>
      parseCart(
        await transport(`/store-cart/me/items/${encodeURIComponent(entryId)}`, { method: 'DELETE' }),
      ),
  };
}
