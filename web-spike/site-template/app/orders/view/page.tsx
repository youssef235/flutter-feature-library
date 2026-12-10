'use client';

import { useEffect, useState } from 'react';
import { BoldOrderDetailPage } from '@/features/store-orders/presentation/bold/BoldOrderDetailPage';
import type { OrderDetail } from '@/features/store-orders/domain/order';
import { browserStoreOrders } from '@/lib/catalog';
import { builtPalette } from '@/lib/site-palette';
import { useAddressId } from '@/lib/use-address-id';
import { paths } from '@/lib/paths';

/** An order this build never saw: the worker sends every `/orders/<number>/` here. */
const palette = builtPalette();

export default function OrderRuntimePage() {
  const number = useAddressId();
  const [order, setOrder] = useState<OrderDetail | null>(null);
  const [missing, setMissing] = useState(false);

  useEffect(() => {
    if (number === null) return;
    if (!number) {
      setMissing(true);
      return;
    }
    let active = true;
    browserStoreOrders()
      .detail(number)
      .then((found) => {
        if (!active) return;
        if (found) setOrder(found);
        else setMissing(true);
      })
      .catch(() => {
        if (active) setMissing(true);
      });
    return () => {
      active = false;
    };
  }, [number]);

  if (missing) {
    return (
      <main style={{ padding: '96px 24px' }}>
        <h1 style={{ fontSize: 28 }}>الطلب مش موجود</h1>
        <p style={{ marginTop: 12 }}>{paths.orders && <a href={paths.orders}>رجوع لكل الطلبات</a>}</p>
      </main>
    );
  }
  if (!order) {
    return (
      <main style={{ padding: '96px 24px' }}>
        <p>جارٍ تحميل الطلب…</p>
      </main>
    );
  }
  return <BoldOrderDetailPage order={order} rating={null} palette={palette} />;
}
