'use client';

import Link from 'next/link';
import { useEffect, useState } from 'react';
import type { BoldPalette } from '@/design/bold/palettes';
import { BoldChrome } from '@/components/bold/BoldChrome';
import { arabicDigits, formatPrice } from '@/lib/format';
import { browserOrders } from '@/lib/catalog';
import { paths } from '@/lib/paths';
import type { RestaurantOrder } from '../../domain/order';
import styles from '@/design/bold/site.module.css';

type Props = { restaurantName: string; orders: RestaurantOrder[]; palette: BoldPalette };

/**
 * The customer's own orders for this restaurant, newest first, with where each
 * one is. Read-only: an order is placed by the app's checkout, and the site
 * shows what was placed rather than inventing a second checkout.
 */
export function BoldOrdersPage({ restaurantName, orders: built, palette }: Props) {
  const [orders, setOrders] = useState(built);
  const [ready, setReady] = useState(built.length > 0);

  useEffect(() => {
    let active = true;
    browserOrders()
      .list()
      .then((fresh) => {
        if (active) setOrders(fresh);
      })
      .catch(() => {
        /* the baked list, or the empty state, stands */
      })
      .finally(() => {
        if (active) setReady(true);
      });
    return () => {
      active = false;
    };
  }, []);

  return (
    <BoldChrome storeName={restaurantName} palette={palette} marquee={['طلباتي', restaurantName]} cartCount={0}>
      <section className={styles.stage}>
        <div className={styles.column}>
          <aside className={styles.aside}>
            <p className={styles.label}>الحساب</p>
            <h1 className={styles.masthead}>طلباتي</h1>
            <p className={styles.blockSub}>{ready ? `${arabicDigits(String(orders.length))} طلب` : '…'}</p>
          </aside>
        </div>

        <div className={styles.flow}>
          {ready && orders.length === 0 && (
            <div className={styles.emptyState}>
              <h2 className={styles.emptyTitle}>مفيش طلبات لسه</h2>
              <p className={styles.emptyBody}>
                أول ما تعمل طلب من المنيو، هتلاقيه هنا بحالته وتفاصيله، وممكن تتابع خطوات التوصيل.
              </p>
              <div className={styles.emptyActions}>
                <Link className={styles.primary} href={paths.home}>
                  <span>افتح المنيو</span>
                </Link>
              </div>
            </div>
          )}

          {orders.map((order) => (
            <article className={styles.card} key={order.id}>
              <div className={styles.cardBody}>
                <p className={styles.label}>{order.statusLabel || order.status}</p>
                <p className={styles.cardName}>طلب {order.orderNumber}</p>
                <p className={styles.cardOld}>{order.placedLabel}</p>

                <div className={styles.sheet}>
                  {order.lines.map((line, index) => (
                    <div className={styles.sheetRow} key={`${order.id}-${index}`}>
                      <span className={styles.sheetKey}>
                        {line.itemName}
                        {line.customization ? ` · ${line.customization}` : ''} ×{' '}
                        {arabicDigits(String(line.quantity))}
                      </span>
                      <span className={styles.sheetVal}>{formatPrice(line.lineTotal)}</span>
                    </div>
                  ))}
                  <div className={styles.sheetRow}>
                    <span className={styles.sheetKey}>الإجمالي</span>
                    <span className={styles.sheetVal}>{formatPrice(order.total)}</span>
                  </div>
                </div>

                {order.steps.length > 0 && (
                  <div className={styles.steps}>
                    {order.steps.map((step, index) => (
                      <div className={styles.step} key={`${order.id}-step-${index}`}>
                        <span className={styles.stepNum}>{arabicDigits(String(index + 1))}</span>
                        <span>{step.label}</span>
                        <span className={styles.sheetVal}>{step.timeLabel}</span>
                      </div>
                    ))}
                  </div>
                )}
              </div>
            </article>
          ))}
        </div>
      </section>
    </BoldChrome>
  );
}
