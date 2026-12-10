/**
 * The cart as the site speaks about it. Plain data and a port; no transport,
 * no framework.
 */

/** How the order reaches the customer. The server names two. */
export type ShippingMethod = 'DELIVERY' | 'PICKUP';

export const shippingMethods: Array<{ id: ShippingMethod; label: string; eta: string }> = [
  { id: 'DELIVERY', label: 'توصيل', eta: 'من ٢ لـ ٣ أيام' },
  { id: 'PICKUP', label: 'استلام من الفرع', eta: 'نفس اليوم' },
];

export function shippingLabel(method: ShippingMethod): string {
  return shippingMethods.find((entry) => entry.id === method)?.label ?? method;
}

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

/** A city the owner delivers to, with the price the server charges for it. */
export type ShippingCity = {
  id: string;
  name: string;
  price: number;
};

/** A delivery address the customer already saved for this app. */
export type Address = {
  id: string;
  label: string;
  details: string;
  cityId: string;
  cityName: string;
};

export type Cart = {
  entries: CartEntry[];
  itemCount: number;
  subtotal: number;
  /** خصم تخفيضات الموسم, the server's own number. */
  seasonDiscount: number;
  shippingMethod: ShippingMethod;
  shippingCost: number;
  total: number;
  freeShippingThreshold: number;
  remainingForFreeShipping: number;
  shippingCity: ShippingCity | null;
  /** The server cannot price delivery until it knows the city. */
  needsCity: boolean;
  shippingLabel: string;
  couponCode: string;
  couponDiscount: number;
};

export const emptyCart: Cart = {
  entries: [],
  itemCount: 0,
  subtotal: 0,
  seasonDiscount: 0,
  shippingMethod: 'DELIVERY',
  shippingCost: 0,
  total: 0,
  freeShippingThreshold: 5000,
  remainingForFreeShipping: 0,
  shippingCity: null,
  needsCity: false,
  shippingLabel: '',
  couponCode: '',
  couponDiscount: 0,
};

/** Every cart call carries how the order is delivered, and where. */
export type CartQuery = {
  shipping?: ShippingMethod;
  cityId?: string | null;
};

export type AddToCartInput = {
  productId: string;
  quantity: number;
  sizeLabel?: string;
  colorLabel?: string;
};

export type CheckoutInput = {
  addressLabel: string;
  shippingMethod: ShippingMethod;
  paymentLabel?: string;
  cityId?: string;
};

export type CheckoutResult = {
  orderNumber: string;
  itemCount: number;
  total: number;
  shippingMethod: ShippingMethod;
  addressLabel: string;
  paymentLabel: string;
  shippingCityName: string;
  shippingLabel: string;
  etaLabel: string;
};

/**
 * The exact body `POST /store-cart/{userId}/checkout` takes. Kept in the
 * domain so the page can show a customer what will be sent before anything
 * is sent.
 */
export function checkoutRequest(input: CheckoutInput): Record<string, string> {
  const body: Record<string, string> = {
    addressLabel: input.addressLabel,
    shippingMethod: input.shippingMethod,
  };
  if (input.paymentLabel) body.paymentLabel = input.paymentLabel;
  if (input.cityId) body.cityId = input.cityId;
  return body;
}

export type CartRepository = {
  cart(query?: CartQuery): Promise<Cart>;
  add(input: AddToCartInput, query?: CartQuery): Promise<Cart>;
  changeQuantity(entryId: string, quantity: number, query?: CartQuery): Promise<Cart>;
  remove(entryId: string, query?: CartQuery): Promise<Cart>;
  applyCoupon(code: string, query?: CartQuery): Promise<Cart>;
  removeCoupon(query?: CartQuery): Promise<Cart>;
  cities(): Promise<ShippingCity[]>;
  addresses(): Promise<Address[]>;
  paymentMethods(): Promise<string[]>;
  checkout(input: CheckoutInput): Promise<CheckoutResult>;
};
