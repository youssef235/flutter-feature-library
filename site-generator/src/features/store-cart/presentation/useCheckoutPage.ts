'use client';

import { useCallback, useEffect, useState } from 'react';
import { browserCart } from '@/lib/catalog';
import {
  checkoutRequest,
  emptyCart,
  type Address,
  type Cart,
  type ShippingCity,
  type ShippingMethod,
} from '../domain/cart';

/**
 * The checkout page's state: the cart priced for the chosen delivery, the two
 * lists the app also reads (cities, saved addresses), the payment labels the
 * server offers, and the exact request body that would be sent.
 *
 * It never sends the order. Placing an order is a commitment, so the page
 * stops at the review step and hands the request to the reader.
 */
const TIMEOUT_MS = 8000;

export function useCheckoutPage() {
  const [cart, setCart] = useState<Cart>(emptyCart);
  const [cities, setCities] = useState<ShippingCity[]>([]);
  const [addresses, setAddresses] = useState<Address[]>([]);
  const [payments, setPayments] = useState<string[]>(['الدفع عند الاستلام']);
  const [shipping, setShipping] = useState<ShippingMethod>('DELIVERY');
  const [cityId, setCityId] = useState<string | null>(null);
  const [addressLabel, setAddressLabel] = useState('');
  const [paymentLabel, setPaymentLabel] = useState<string | null>(null);
  const [ready, setReady] = useState(false);
  const [priced, setPriced] = useState(false);
  /** The priced cart is what the page is about: without it there is nothing to review. */
  const [state, setState] = useState<'loading' | 'ready' | 'failed'>('loading');
  const [attempt, setAttempt] = useState(0);

  useEffect(() => {
    let active = true;
    const cartRepo = browserCart();
    Promise.allSettled([cartRepo.cities(), cartRepo.addresses(), cartRepo.paymentMethods()]).then(
      ([cityList, addressList, paymentList]) => {
        if (!active) return;
        if (cityList.status === 'fulfilled') {
          setCities(cityList.value);
          // A store with no delivery cities cannot price a delivery, so the
          // page opens on the one method that works instead of a dead end.
          if (cityList.value.length === 0) setShipping('PICKUP');
        }
        if (addressList.status === 'fulfilled') {
          setAddresses(addressList.value);
          const first = addressList.value[0];
          if (first) {
            setAddressLabel(first.details || first.label);
            if (first.cityId) setCityId(first.cityId);
          }
        }
        if (paymentList.status === 'fulfilled' && paymentList.value.length > 0) {
          setPayments(paymentList.value);
          setPaymentLabel(paymentList.value[0]);
        }
      },
    );
    return () => {
      active = false;
    };
  }, []);

  useEffect(() => {
    let active = true;
    // A cart that never answers is a failure the reader can act on, not a
    // spinner and not a zero total: the timer turns it into the retry state.
    const timer = setTimeout(() => {
      if (active) setState('failed');
    }, TIMEOUT_MS);
    browserCart()
      .cart({ shipping, cityId })
      .then((fresh) => {
        if (!active) return;
        setCart(fresh);
        setPriced(true);
        setState('ready');
      })
      .catch(() => {
        if (active) setState('failed');
      })
      .finally(() => {
        clearTimeout(timer);
        if (active) setReady(true);
      });
    return () => {
      active = false;
      clearTimeout(timer);
    };
  }, [shipping, cityId, attempt]);

  const request = checkoutRequest({
    addressLabel: addressLabel.trim(),
    shippingMethod: shipping,
    ...(paymentLabel ? { paymentLabel } : {}),
    ...(shipping === 'DELIVERY' && cityId ? { cityId } : {}),
  });

  const needsCity = shipping === 'DELIVERY' && cityId === null;
  const canReview = cart.entries.length > 0 && addressLabel.trim().length > 0 && !needsCity;

  const retry = useCallback(() => {
    setState('loading');
    setAttempt((count) => count + 1);
  }, []);

  const selectAddress = useCallback((address: Address) => {
    setAddressLabel(address.details || address.label);
    if (address.cityId) setCityId(address.cityId);
  }, []);

  return {
    cart,
    cities,
    addresses,
    payments,
    shipping,
    setShipping,
    cityId,
    setCityId,
    addressLabel,
    setAddressLabel,
    paymentLabel,
    setPaymentLabel,
    selectAddress,
    request,
    needsCity,
    canReview,
    ready,
    priced,
    state,
    retry,
  };
}
