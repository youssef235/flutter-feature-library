/**
 * A store order as the site speaks about it: plain data and a port.
 *
 * The wire shape is the app's own (`/store-orders/{userId}` and
 * `/store-orders/{userId}/{number}`), mirrored field for field.
 */

export type OrderCard = {
  number: string;
  status: string;
  statusLabel: string;
  badgeStyle: string;
  etaLabel: string;
  itemsSummary: string;
  itemCount: number;
  total: number;
};

export type OrderLine = {
  productId: string;
  name: string;
  optionsLabel: string;
  quantity: number;
  unitPrice: number;
  imageUrl: string | null;
};

export type OrderStep = { title: string; subtitle: string; atLabel: string; state: string };

export type OrderDetail = {
  number: string;
  status: string;
  statusLabel: string;
  etaLabel: string;
  courier: string;
  trackingNumber: string;
  lines: OrderLine[];
  steps: OrderStep[];
  subtotal: number;
  seasonDiscount: number;
  shippingCost: number;
  total: number;
  couponCode: string;
  couponDiscount: number;
};

/** The rating the person left for this order, when they left one. */
export type OrderRating = {
  foodRating: number;
  courierRating: number;
  tags: string[];
  note: string;
  tipAmount: number;
};

export const noOrders: OrderCard[] = [];

export type OrdersRepository = {
  list(): Promise<OrderCard[]>;
  detail(number: string): Promise<OrderDetail | null>;
  rating(number: string): Promise<OrderRating | null>;
};
