'use client';

import Link from 'next/link';
import { useEffect, useState } from 'react';
import type { BoldPalette } from '@/design/bold/palettes';
import { BoldChrome } from '@/components/bold/BoldChrome';
import { arabicDigits, formatPrice } from '@/lib/format';
import { paths } from '@/lib/paths';
import { browserStoreOrders } from '@/lib/catalog';
import { noOrders, type OrderCard } from '../../domain/order';
import styles from '@/design/bold/site.module.css';

type Props = { storeName: string; baked: OrderCard[]; palette: BoldPalette };

/** How long to wait for the app before saying so instead of spinning. */
const TIMEOUT_MS = 8000;

/** Every order the person placed, newest first, each one openable. */
export function BoldOrdersListPage({ storeName, baked, palette }: Props) {
  const [orders, setOrders] = useState<OrderCard[]>(baked);
  const [state, setState] = useState<'loading' | 'ready' | 'failed'>('loading');

  useEffect(() => {
    let active = true;
    const timer = setTimeout(() => {
      if (active) setState('failed');
    }, TIMEOUT_MS);
    browserStoreOrders()
      .list()
      .then((fresh) => {
        if (!active) return;
        setOrders(fresh);
        setState('ready');
      })
      .catch(() => {
        if (active) setState('failed');
      })
      .finally(() => clearTimeout(timer));
    return () => {
      active = false;
      clearTimeout(timer);
    };
  }, []);

  return (
    <BoldChrome storeName={storeName} palette={palette} marquee={['طلباتي', storeName]} cartCount={0}>
      <section className={styles.stage}>
        <div className={styles.column}>
          <aside className={styles.aside}>
            <p className={styles.label}>الحساب</p>
            <h1 className={`${styles.masthead} ${styles.mastheadHome}`}>طلباتي</h1>
            <p className={styles.blockSub}>
              {orders.length > 0
                ? `${arabicDigits(String(orders.length))} طلب`
                : 'كل طلب تعمله هتلاقيه هنا بحالته وتفاصيله.'}
            </p>
          </aside>
        </div>

        <div className={styles.flow}>
          {state === 'loading' && <p className={styles.empty}>…</p>}

          {state === 'failed' && (
            <div className={styles.emptyState}>
              <h2 className={styles.emptyTitle}>مش قادرين نجيب طلباتك دلوقتي</h2>
              <p className={styles.emptyBody}>جرّب تحديث الصفحة بعد شوية.</p>
              <div className={styles.emptyActions}>
                <button className={styles.primary} type="button" onClick={() => window.location.reload()}>
                  <span>جرّب تاني</span>
                </button>
              </div>
            </div>
          )}

          {state === 'ready' && orders.length === 0 && (
            <div className={styles.emptyState}>
              <h2 className={styles.emptyTitle}>مفيش طلبات لسه</h2>
              <p className={styles.emptyBody}>
                أول ما تعمل طلب، هتلاقيه هنا بحالته وخطوات التوصيل وتفاصيله.
              </p>
              {paths.home && (
                <div className={styles.emptyActions}>
                  <Link className={styles.primary} href={paths.home}>
                    <span>اتفرج على المتجر</span>
                  </Link>
                </div>
              )}
            </div>
          )}

          {state === 'ready' &&
            orders.map((order) => (
              <Link
                className={styles.catRow}
                key={order.number}
                href={paths.order ? paths.order(order.number) : paths.home}
              >
                <span className={styles.catName}>{order.number}</span>
                <span className={styles.catMeta}>
                  {order.statusLabel || order.status}
                  {order.etaLabel ? ` · ${order.etaLabel}` : ''} ·{' '}
                  {arabicDigits(String(order.itemCount))} قطعة · {formatPrice(order.total)}
                </span>
              </Link>
            ))}
        </div>
      </section>
    </BoldChrome>
  );
}
