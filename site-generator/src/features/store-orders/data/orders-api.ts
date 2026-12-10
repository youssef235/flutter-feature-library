/**
 * Orders' data layer: the app's own `/store-orders/*` and `/ratings/*`.
 *
 * In the browser the site asks for `/store-orders/me/...` and `/ratings/me/...`
 * and its worker fills in the person's id, so no page names a user.
 */

import { HttpError, type Transport } from '@/lib/http';
import {
  type OrderCard,
  type OrderDetail,
  type OrderLine,
  type OrderRating,
  type OrderStep,
  type OrdersRepository,
} from '../domain/order';

const text = (value: unknown): string => (typeof value === 'string' ? value.trim() : '');
const num = (value: unknown, fallback = 0): number =>
  typeof value === 'number' && Number.isFinite(value) ? value : fallback;
const list = (value: unknown): Record<string, unknown>[] =>
  Array.isArray(value) ? value.map((entry) => (entry ?? {}) as Record<string, unknown>) : [];

export function parseOrderCards(raw: unknown): OrderCard[] {
  const source = (raw ?? {}) as Record<string, unknown>;
  return list(source.orders)
    .map((entry) => ({
      number: text(entry.number),
      status: text(entry.status),
      statusLabel: text(entry.statusLabel),
      badgeStyle: text(entry.badgeStyle),
      etaLabel: text(entry.etaLabel),
      itemsSummary: text(entry.itemsSummary),
      itemCount: num(entry.itemCount),
      total: num(entry.total),
    }))
    .filter((entry) => entry.number !== '');
}

export function parseOrderDetail(raw: unknown): OrderDetail | null {
  const source = (raw ?? {}) as Record<string, unknown>;
  if (!text(source.number)) return null;
  const lines: OrderLine[] = list(source.lines).map((entry) => ({
    productId: text(entry.productId),
    name: text(entry.name),
    optionsLabel: text(entry.optionsLabel),
    quantity: num(entry.quantity),
    unitPrice: num(entry.unitPrice),
    imageUrl: text(entry.imageUrl) || null,
  }));
  const steps: OrderStep[] = list(source.steps).map((entry) => ({
    title: text(entry.title),
    subtitle: text(entry.subtitle),
    atLabel: text(entry.atLabel),
    state: text(entry.state),
  }));
  return {
    number: text(source.number),
    status: text(source.status),
    statusLabel: text(source.statusLabel),
    etaLabel: text(source.etaLabel),
    courier: text(source.courier),
    trackingNumber: text(source.trackingNumber),
    lines,
    steps,
    subtotal: num(source.subtotal),
    seasonDiscount: num(source.seasonDiscount),
    shippingCost: num(source.shippingCost),
    total: num(source.total),
    couponCode: text(source.couponCode),
    couponDiscount: num(source.couponDiscount),
  };
}

export function parseRating(raw: unknown): OrderRating | null {
  const source = (raw ?? {}) as Record<string, unknown>;
  const food = num(source.foodRating);
  if (food === 0) return null;
  return {
    foodRating: food,
    courierRating: num(source.courierRating),
    tags: Array.isArray(source.tags) ? source.tags.map((tag) => String(tag)) : [],
    note: text(source.note),
    tipAmount: num(source.tipAmount),
  };
}

/** An order that is not there answers null; anything else is a real failure. */
async function maybe<T>(work: () => Promise<unknown>, parse: (raw: unknown) => T | null): Promise<T | null> {
  try {
    return parse(await work());
  } catch (error) {
    if (error instanceof HttpError && (error.status === 404 || error.status === 403)) return null;
    throw error;
  }
}

export function createOrdersRepository(transport: Transport): OrdersRepository {
  return {
    list: async () => parseOrderCards(await transport<unknown>('/store-orders/me')),
    detail: (number) =>
      maybe(() => transport<unknown>(`/store-orders/me/${encodeURIComponent(number)}`), parseOrderDetail),
    // NOT_RATED is the app's answer for "no rating yet": a null, not an error.
    rating: (number) =>
      maybe(() => transport<unknown>(`/ratings/me/${encodeURIComponent(number)}`), parseRating),
  };
}
