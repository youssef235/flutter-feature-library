/** Coupons' data layer: `GET /store-coupons/{userId}` (app-only, app tokens
 *  allowed). The wallet's two envelopes are read as available and past. */

import type { Transport } from '@/lib/http';
import { emptyWallet, type Coupon, type CouponWallet, type CouponsRepository } from '../domain/coupon';

const text = (value: unknown): string => (typeof value === 'string' ? value.trim() : '');
const list = (value: unknown): Record<string, unknown>[] =>
  Array.isArray(value) ? value.map((entry) => (entry ?? {}) as Record<string, unknown>) : [];

function parseCoupon(entry: Record<string, unknown>): Coupon {
  return {
    code: text(entry.code),
    title: text(entry.title),
    terms: text(entry.terms),
    validityLabel: text(entry.validityLabel),
    state: text(entry.state),
  };
}

export function parseWallet(raw: unknown): CouponWallet {
  const source = (raw ?? {}) as Record<string, unknown>;
  const available = list(source.available).map(parseCoupon);
  const past = list(source.history).map(parseCoupon);
  if (available.length === 0 && past.length === 0) return emptyWallet;
  return { available, past };
}

export function createCouponsRepository(transport: Transport): CouponsRepository {
  return { wallet: async () => parseWallet(await transport<unknown>('/store-coupons/me')) };
}
