'use client';

import Link from 'next/link';
import { useEffect, useState } from 'react';
import type { BoldPalette } from '@/design/bold/palettes';
import { BoldChrome } from '@/components/bold/BoldChrome';
import { arabicDigits, formatPrice } from '@/lib/format';
import { paths } from '@/lib/paths';
import { browserStoreOrders } from '@/lib/catalog';
import type { OrderDetail, OrderRating } from '../../domain/order';
import styles from '@/design/bold/site.module.css';

type Props = { order: OrderDetail; rating: OrderRating | null; palette: BoldPalette };

const TIMEOUT_MS = 8000;

/**
 * One order, opened: what was in it, where it is, what it cost, and what the
 * person said about it.
 *
 * The rating is read here and only shown when it exists. Writing a rating is a
 * write to the person's own record, so it stays in the app, the same rule the
 * checkout and the booking confirmation follow.
 */
export function BoldOrderDetailPage({ order, rating: baked, palette }: Props) {
  const [rating, setRating] = useState<OrderRating | null>(baked);
  const [state, setState] = useState<'loading' | 'ready' | 'failed'>('loading');

  useEffect(() => {
    let active = true;
    const timer = setTimeout(() => {
      if (active) setState('failed');
    }, TIMEOUT_MS);
    browserStoreOrders()
      .rating(order.number)
      .then((fresh) => {
        if (!active) return;
        setRating(fresh);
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
  }, [order.number]);

  return (
    <BoldChrome
      storeName={order.number}
      palette={palette}
      marquee={[order.number, order.statusLabel || order.status]}
      cartCount={0}
    >
      <section className={styles.stage}>
        <div className={styles.column}>
          <aside className={styles.aside}>
            <p className={styles.label}>{order.statusLabel || order.status}</p>
            <h1 className={`${styles.masthead} ${styles.mastheadHome}`}>{order.number}</h1>
            <p className={styles.blockSub}>
              {order.etaLabel || 'تفاصيل الطلب وخطواته.'}
            </p>
            <div className={styles.facts}>
              {order.courier && (
                <div className={styles.fact}>
                  <span>المندوب</span>
                  <span className={styles.factValue}>{order.courier}</span>
                </div>
              )}
              {order.trackingNumber && (
                <div className={styles.fact}>
                  <span>رقم التتبع</span>
                  <span className={styles.factValue}>{order.trackingNumber}</span>
                </div>
              )}
              <div className={styles.fact}>
                <span>الإجمالي</span>
                <span className={styles.factValue}>{formatPrice(order.total)}</span>
              </div>
            </div>
            {paths.orders && (
              <Link className={styles.backLink} href={paths.orders}>
                رجوع لكل الطلبات
              </Link>
            )}
          </aside>
        </div>

        <div className={styles.flow}>
          {order.steps.length > 0 && (
            <section className={styles.section}>
              <div className={styles.head}>
                <p className={styles.label}>خطوات الطلب</p>
              </div>
              {order.steps.map((step) => (
                <div className={styles.sheetRow} key={`${step.title}-${step.atLabel}`}>
                  <span className={styles.sheetKey}>{step.title}</span>
                  <span className={styles.sheetVal}>
                    {[step.atLabel, step.subtitle].filter(Boolean).join(' · ')}
                  </span>
                </div>
              ))}
            </section>
          )}

          <section className={styles.section}>
            <div className={styles.head}>
              <p className={styles.label}>المنتجات</p>
              <span className={styles.headCount}>
                {arabicDigits(String(order.lines.length))} صنف
              </span>
            </div>
            {order.lines.map((line) => (
              <div className={styles.catRow} key={`${line.productId}-${line.optionsLabel}`}>
                <span className={styles.catName}>{line.name}</span>
                <span className={styles.catMeta}>
                  {line.optionsLabel ? `${line.optionsLabel} · ` : ''}
                  {arabicDigits(String(line.quantity))} × {formatPrice(line.unitPrice)}
                </span>
              </div>
            ))}
          </section>

          <section className={styles.section}>
            <div className={styles.head}>
              <p className={styles.label}>الحساب</p>
            </div>
            <div className={styles.sheetRow}>
              <span className={styles.sheetKey}>المجموع الفرعي</span>
              <span className={styles.sheetVal}>{formatPrice(order.subtotal)}</span>
            </div>
            {order.seasonDiscount > 0 && (
              <div className={styles.sheetRow}>
                <span className={styles.sheetKey}>خصم الموسم</span>
                <span className={styles.sheetVal}>-{formatPrice(order.seasonDiscount)}</span>
              </div>
            )}
            {order.couponDiscount > 0 && (
              <div className={styles.sheetRow}>
                <span className={styles.sheetKey}>
                  خصم الكود{order.couponCode ? ` (${order.couponCode})` : ''}
                </span>
                <span className={styles.sheetVal}>-{formatPrice(order.couponDiscount)}</span>
              </div>
            )}
            <div className={styles.sheetRow}>
              <span className={styles.sheetKey}>الشحن</span>
              <span className={styles.sheetVal}>
                {order.shippingCost === 0 ? 'مجاني' : formatPrice(order.shippingCost)}
              </span>
            </div>
            <div className={styles.sheetRow}>
              <span className={styles.sheetKey}>الإجمالي</span>
              <span className={styles.sheetVal}>{formatPrice(order.total)}</span>
            </div>
          </section>

          <section className={styles.section}>
            <div className={styles.head}>
              <p className={styles.label}>تقييمك</p>
              <span className={styles.headCount}>
                {state === 'loading' ? '…' : rating ? `${arabicDigits(String(rating.foodRating))} من ٥` : ''}
              </span>
            </div>
            {state === 'failed' && <p className={styles.note}>مش قادرين نقرا التقييم دلوقتي.</p>}
            {state === 'ready' && rating && (
              <>
                <p className={styles.note}>
                  الأكل {arabicDigits(String(rating.foodRating))} من ٥
                  {rating.courierRating > 0
                    ? ` · المندوب ${arabicDigits(String(rating.courierRating))} من ٥`
                    : ''}
                </p>
                {rating.note && <p className={styles.note}>{rating.note}</p>}
                {rating.tags.length > 0 && <p className={styles.note}>{rating.tags.join(' · ')}</p>}
              </>
            )}
            {state === 'ready' && !rating && (
              <p className={styles.note}>
                لسه ما قيّمتش الطلب ده. التقييم بيتم من التطبيق بعد التسليم.
              </p>
            )}
          </section>
        </div>
      </section>
    </BoldChrome>
  );
}
