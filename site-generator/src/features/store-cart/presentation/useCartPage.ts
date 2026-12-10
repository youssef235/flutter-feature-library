'use client';

import { useCallback, useEffect, useState } from 'react';
import { browserCart } from '@/lib/catalog';
import { HttpError } from '@/lib/http';
import { emptyCart, type Cart } from '../domain/cart';

function messageFor(error: unknown): string {
  if (error instanceof HttpError && error.status === 404) return 'الكود ده مش موجود';
  return 'مش قادرين نكمّل دلوقتي، جرّب تاني';
}

/**
 * The cart page's state: one read, then the writes the page performs. Every
 * call goes through the cart's data layer; nothing here knows a URL.
 */
export function useCartPage() {
  const [cart, setCart] = useState<Cart>(emptyCart);
  const [ready, setReady] = useState(false);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    let active = true;
    browserCart()
      .cart()
      .then((fresh) => {
        if (active) setCart(fresh);
      })
      .catch(() => {
        if (active) setError('السلة مش متاحة دلوقتي');
      })
      .finally(() => {
        if (active) setReady(true);
      });
    return () => {
      active = false;
    };
  }, []);

  const act = useCallback(async (work: () => Promise<Cart>) => {
    setBusy(true);
    try {
      setCart(await work());
      setError(null);
      return true;
    } catch (failure) {
      setError(messageFor(failure));
      return false;
    } finally {
      setBusy(false);
    }
  }, []);

  const setQuantity = useCallback(
    (entryId: string, quantity: number) =>
      act(() => browserCart().changeQuantity(entryId, Math.max(1, quantity))),
    [act],
  );

  const remove = useCallback((entryId: string) => act(() => browserCart().remove(entryId)), [act]);

  const applyCoupon = useCallback((code: string) => act(() => browserCart().applyCoupon(code)), [act]);

  const removeCoupon = useCallback(() => act(() => browserCart().removeCoupon()), [act]);

  return { cart, ready, busy, error, setQuantity, remove, applyCoupon, removeCoupon };
}
