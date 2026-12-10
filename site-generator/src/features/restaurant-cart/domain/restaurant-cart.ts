/**
 * The restaurant cart, in the shape the app's own `/cart/{userId}` uses.
 *
 * Unlike the store cart, this one is written whole: the client sends the cart
 * it wants and the server answers with the repriced cart. So every edit here
 * is "compute the new lines, send them".
 */

import type { MenuItem, MenuOption } from '@/features/restaurant-catalog/domain/menu';

export type RestaurantCartLine = {
  itemId: string;
  itemName: string;
  sizeLabel: string;
  extraLabels: string[];
  quantity: number;
  unitPrice: number;
};

export type RestaurantCoupon = { code: string; percentOff: number };

export type RestaurantCart = {
  entries: RestaurantCartLine[];
  coupon: RestaurantCoupon | null;
  subtotal: number;
  discount: number;
  serviceFee: number;
  shippingCost: number;
  needsCity: boolean;
  total: number;
};

export const emptyRestaurantCart: RestaurantCart = {
  entries: [],
  coupon: null,
  subtotal: 0,
  discount: 0,
  serviceFee: 0,
  shippingCost: 0,
  needsCity: false,
  total: 0,
};

/** A line's identity inside the cart: the dish, its size, its extras. */
export function lineKey(line: RestaurantCartLine): string {
  return `${line.itemId}|${line.sizeLabel}|${[...line.extraLabels].sort().join('+')}`;
}

export function itemCount(cart: RestaurantCart): number {
  return cart.entries.reduce((total, line) => total + line.quantity, 0);
}

export function lineTotal(line: RestaurantCartLine): number {
  return line.unitPrice * line.quantity;
}

/** The dish's price with the chosen size and extras, which is what the API stores. */
export function pricedUnit(item: MenuItem, size: MenuOption | null, extras: MenuOption[]): number {
  return item.price + (size?.price ?? 0) + extras.reduce((total, extra) => total + extra.price, 0);
}

export function addedLines(
  entries: RestaurantCartLine[],
  item: MenuItem,
  size: MenuOption | null,
  extras: MenuOption[],
  quantity: number,
): RestaurantCartLine[] {
  const line: RestaurantCartLine = {
    itemId: item.id,
    itemName: item.name,
    sizeLabel: size?.label ?? '',
    extraLabels: extras.map((extra) => extra.label),
    quantity: Math.max(1, quantity),
    unitPrice: pricedUnit(item, size, extras),
  };
  const key = lineKey(line);
  const existing = entries.findIndex((entry) => lineKey(entry) === key);
  if (existing === -1) return [...entries, line];
  return entries.map((entry, index) =>
    index === existing ? { ...entry, quantity: entry.quantity + line.quantity } : entry,
  );
}

export function withQuantity(
  entries: RestaurantCartLine[],
  key: string,
  quantity: number,
): RestaurantCartLine[] {
  return entries.map((entry) =>
    lineKey(entry) === key ? { ...entry, quantity: Math.max(1, quantity) } : entry,
  );
}

export function withoutLine(entries: RestaurantCartLine[], key: string): RestaurantCartLine[] {
  return entries.filter((entry) => lineKey(entry) !== key);
}

export type RestaurantCartRepository = {
  cart(): Promise<RestaurantCart>;
  save(entries: RestaurantCartLine[], couponCode: string): Promise<RestaurantCart>;
  applyCoupon(code: string): Promise<RestaurantCart>;
  removeCoupon(): Promise<RestaurantCart>;
};
