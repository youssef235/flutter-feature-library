'use client';

import { useCallback, useEffect, useState } from 'react';
import { browserRestaurantCart } from '@/lib/catalog';
import { HttpError } from '@/lib/http';
import {
  emptyRestaurantCart,
  itemCount,
  withQuantity,
  withoutLine,
  type RestaurantCart,
} from '../domain/restaurant-cart';

function messageFor(error: unknown): string {
  if (error instanceof HttpError && error.status === 401) return 'سجّل دخولك عشان تشوف سلتك';
  if (error instanceof HttpError && error.status === 404) return 'الكود ده مش موجود';
  return 'مش قادرين نكمّل دلوقتي، جرّب تاني';
}

/**
 * The restaurant cart page's state. Every write sends the whole cart, because
 * that is the app's contract; nothing here knows a URL.
 */
export function useRestaurantCartPage() {
  const [cart, setCart] = useState<RestaurantCart>(emptyRestaurantCart);
  const [ready, setReady] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    let active = true;
    browserRestaurantCart()
      .cart()
      .then((fresh) => {
        if (active) setCart(fresh);
      })
      .catch((failure) => {
        if (active) setError(messageFor(failure));
      })
      .finally(() => {
        if (active) setReady(true);
      });
    return () => {
      active = false;
    };
  }, []);

  const act = useCallback(async (work: () => Promise<RestaurantCart>) => {
    setBusy(true);
    try {
      setCart(await work());
      setError(null);
    } catch (failure) {
      setError(messageFor(failure));
    } finally {
      setBusy(false);
    }
  }, []);

  const couponCode = cart.coupon?.code ?? '';

  const save = useCallback(
    (entries: RestaurantCart['entries']) =>
      act(() => browserRestaurantCart().save(entries, couponCode)),
    [act, couponCode],
  );

  const setQuantity = useCallback(
    (key: string, quantity: number) => void save(withQuantity(cart.entries, key, quantity)),
    [cart.entries, save],
  );

  const remove = useCallback((key: string) => void save(withoutLine(cart.entries, key)), [cart.entries, save]);

  const applyCoupon = useCallback(
    (code: string) => void act(() => browserRestaurantCart().applyCoupon(code)),
    [act],
  );

  const removeCoupon = useCallback(() => void act(() => browserRestaurantCart().removeCoupon()), [act]);

  return {
    cart,
    count: itemCount(cart),
    ready,
    busy,
    error,
    setQuantity,
    remove,
    applyCoupon,
    removeCoupon,
  };
}
