'use client';

import { useCallback, useEffect, useState } from 'react';
import { browserCart } from '@/lib/catalog';
import { emptyCart, type AddToCartInput, type Cart } from '../domain/cart';

/**
 * The cart a page needs: the current count for the bar, and the two writes a
 * product page performs. Every call goes through the cart's data layer.
 */
export function useCart() {
  const [cart, setCart] = useState<Cart>(emptyCart);
  const [busy, setBusy] = useState(false);

  const refresh = useCallback(() => {
    browserCart()
      .cart()
      .then(setCart)
      .catch(() => {
        /* the badge simply stays as it was */
      });
  }, []);

  useEffect(refresh, [refresh]);

  const add = useCallback(async (input: AddToCartInput) => {
    setBusy(true);
    try {
      setCart(await browserCart().add(input));
      return true;
    } catch {
      return false;
    } finally {
      setBusy(false);
    }
  }, []);

  return { cart, count: cart.itemCount, busy, add, refresh, setCart };
}
