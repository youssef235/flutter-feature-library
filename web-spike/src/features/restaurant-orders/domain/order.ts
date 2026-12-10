/**
 * A restaurant order as the app's own `/orders/{userId}` returns it. Read-only
 * on the site for now: placing an order is the app's checkout, and the site
 * shows what was placed.
 */

export type OrderLine = {
  itemName: string;
  quantity: number;
  customization: string;
  unitPrice: number;
  lineTotal: number;
};

export type OrderStep = { label: string; timeLabel: string; state: string };

export type Courier = { name: string; rating: number; vehicleLabel: string };

export type RestaurantOrder = {
  id: number;
  orderNumber: string;
  restaurantName: string;
  lines: OrderLine[];
  status: string;
  statusLabel: string;
  subtotal: number;
  discount: number;
  deliveryFee: number;
  serviceFee: number;
  total: number;
  couponCode: string;
  paymentLabel: string;
  addressLabel: string;
  notes: string;
  placedLabel: string;
  steps: OrderStep[];
  courier: Courier | null;
};

export type OrdersRepository = { list(): Promise<RestaurantOrder[]> };
