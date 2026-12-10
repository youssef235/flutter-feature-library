/** The coupon wallet as the site speaks about it. The only route an app token
 *  may use is `GET /store-coupons/{userId}`; the plain `/coupons` route is not
 *  on the app-token allow-list, so a website never calls it. */

export type Coupon = { code: string; title: string; terms: string; validityLabel: string; state: string };

export type CouponWallet = { available: Coupon[]; past: Coupon[] };

export const emptyWallet: CouponWallet = { available: [], past: [] };

export type CouponsRepository = { wallet(): Promise<CouponWallet> };
