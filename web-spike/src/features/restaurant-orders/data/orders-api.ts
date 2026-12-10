/**
 * The orders data layer: `GET /orders/{userId}`, which the app's orders screen
 * reads. The browser asks for `/orders/me` and the proxy fills the id in.
 */

import type { Transport } from '@/lib/http';
import type { Courier, OrderLine, OrderStep, OrdersRepository, RestaurantOrder } from '../domain/order';

const text = (value: unknown): string => (typeof value === 'string' ? value.trim() : '');
const num = (value: unknown, fallback = 0): number =>
  typeof value === 'number' && Number.isFinite(value) ? value : fallback;

function parseLine(raw: unknown): OrderLine {
  const source = (raw ?? {}) as Record<string, unknown>;
  return {
    itemName: text(source.itemName),
    quantity: num(source.quantity, 1),
    customization: text(source.customization),
    unitPrice: num(source.unitPrice),
    lineTotal: num(source.lineTotal),
  };
}

function parseStep(raw: unknown): OrderStep {
  const source = (raw ?? {}) as Record<string, unknown>;
  return { label: text(source.label), timeLabel: text(source.timeLabel), state: text(source.state) };
}

function parseCourier(raw: unknown): Courier | null {
  if (!raw || typeof raw !== 'object') return null;
  const source = raw as Record<string, unknown>;
  return { name: text(source.name), rating: num(source.rating), vehicleLabel: text(source.vehicleLabel) };
}

export function parseOrder(raw: unknown): RestaurantOrder {
  const source = (raw ?? {}) as Record<string, unknown>;
  return {
    id: num(source.id),
    orderNumber: text(source.orderNumber),
    restaurantName: text(source.restaurantName),
    lines: Array.isArray(source.lines) ? source.lines.map(parseLine) : [],
    status: text(source.status),
    statusLabel: text(source.statusLabel),
    subtotal: num(source.subtotal),
    discount: num(source.discount),
    deliveryFee: num(source.deliveryFee),
    serviceFee: num(source.serviceFee),
    total: num(source.total),
    couponCode: text(source.couponCode),
    paymentLabel: text(source.paymentLabel),
    addressLabel: text(source.addressLabel),
    notes: text(source.notes),
    placedLabel: text(source.placedLabel),
    steps: Array.isArray(source.steps) ? source.steps.map(parseStep) : [],
    courier: parseCourier(source.courier),
  };
}

export function createOrdersRepository(transport: Transport): OrdersRepository {
  return {
    list: async () => {
      const answer = (await transport<unknown>('/orders/me')) as { orders?: unknown };
      return Array.isArray(answer.orders) ? answer.orders.map(parseOrder) : [];
    },
  };
}
