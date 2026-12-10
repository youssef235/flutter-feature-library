/**
 * The cart as the site speaks about it. Plain data and a port; no transport,
 * no framework.
 */

export type CartEntry = {
  id: string;
  productId: string;
  name: string;
  sizeLabel: string;
  colorLabel: string;
  unitPrice: number;
  oldUnitPrice: number | null;
  quantity: number;
  lineTotal: number;
  imageUrl: string | null;
};

export type Cart = {
  entries: CartEntry[];
  itemCount: number;
  subtotal: number;
  shippingCost: number;
  total: number;
};

export const emptyCart: Cart = { entries: [], itemCount: 0, subtotal: 0, shippingCost: 0, total: 0 };

export type AddToCartInput = {
  productId: string;
  quantity: number;
  sizeLabel?: string;
  colorLabel?: string;
};

export type CartRepository = {
  cart(): Promise<Cart>;
  add(input: AddToCartInput): Promise<Cart>;
  changeQuantity(entryId: string, quantity: number): Promise<Cart>;
  remove(entryId: string): Promise<Cart>;
};
