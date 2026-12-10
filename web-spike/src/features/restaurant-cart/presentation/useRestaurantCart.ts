'use client';

import { useCallback, useEffect, useState } from 'react';
import { browserRestaurantCart } from '@/lib/catalog';
import {
  emptyRestaurantCart,
  itemCount,
  type RestaurantCart,
  type RestaurantCartLine,
} from '../domain/restaurant-cart';

/**
 * The restaurant cart a page needs: how many things are in it, for the bar, and
 * one way to write the whole cart back.
 */
export function useRestaurantCart() {
  const [cart, setCart] = useState<RestaurantCart>(emptyRestaurantCart);

  const refresh = useCallback(() => {
    browserRestaurantCart()
      .cart()
      .then(setCart)
      .catch(() => {
        /* the badge stays as it was; the page says what failed */
      });
  }, []);

  useEffect(refresh, [refresh]);

  const save = useCallback(async (entries: RestaurantCartLine[], couponCode: string) => {
    const fresh = await browserRestaurantCart().save(entries, couponCode);
    setCart(fresh);
    return fresh;
  }, []);

  return { cart, count: itemCount(cart), refresh, save };
}
