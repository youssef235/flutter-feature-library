'use client';

import Link from 'next/link';
import { useEffect, useState } from 'react';
import type { BoldPalette } from '@/design/bold/palettes';
import { BoldChrome } from '@/components/bold/BoldChrome';
import { arabicDigits, formatPrice } from '@/lib/format';
import { paths } from '@/lib/paths';
import { browserBookings } from '@/lib/catalog';
import { noBookings, paymentLabel, statusLabel, type BookingRecord } from '../../domain/booking-list';
import styles from '@/design/bold/site.module.css';

type Props = { storeName: string; baked: BookingRecord[]; palette: BoldPalette };

/** How long to wait for the app before saying so instead of spinning. */
const TIMEOUT_MS = 8000;

/** The person's own bookings: what is coming, where, and at what price. */
export function BoldBookingsPage({ storeName, baked, palette }: Props) {
  const [bookings, setBookings] = useState<BookingRecord[]>(baked);
  const [state, setState] = useState<'loading' | 'ready' | 'failed'>('loading');

  useEffect(() => {
    let active = true;
    // A page that waits on the app forever reads as broken: after the timeout
    // it says so, with the action that tries again.
    const timer = setTimeout(() => {
      if (active) setState('failed');
    }, TIMEOUT_MS);
    browserBookings()
      .mine()
      .then((fresh) => {
        if (!active) return;
        setBookings(fresh);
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

  const empty = state === 'ready' && bookings.length === 0;

  return (
    <BoldChrome storeName={storeName} palette={palette} marquee={['حجوزاتي', storeName]} cartCount={0}>
      <section className={styles.stage}>
        <div className={styles.column}>
          <aside className={styles.aside}>
            <p className={styles.label}>الحساب</p>
            <h1 className={`${styles.masthead} ${styles.mastheadHome}`}>حجوزاتي</h1>
            <p className={styles.blockSub}>
              {bookings.length > 0
                ? `${arabicDigits(String(bookings.length))} حجز`
                : 'كل حجز تعمله هيظهر هنا بمعاده وحالته.'}
            </p>
          </aside>
        </div>

        <div className={styles.flow}>
          {state === 'loading' && <p className={styles.empty}>…</p>}

          {state === 'failed' && (
            <div className={styles.emptyState}>
              <h2 className={styles.emptyTitle}>مش قادرين نجيب حجوزاتك دلوقتي</h2>
              <p className={styles.emptyBody}>جرّب تحديث الصفحة بعد شوية.</p>
              <div className={styles.emptyActions}>
                <button className={styles.primary} type="button" onClick={() => window.location.reload()}>
                  <span>جرّب تاني</span>
                </button>
              </div>
            </div>
          )}

          {empty && (
            <div className={styles.emptyState}>
              <h2 className={styles.emptyTitle}>مفيش حجوزات لسه</h2>
              <p className={styles.emptyBody}>
                أول ما تحجز معاد، هتلاقيه هنا بمعاده وحالته وتفاصيله، وتقدر تتابع خطوات الحجز.
              </p>
              {paths.home && (
                <div className={styles.emptyActions}>
                  <Link className={styles.primary} href={paths.home}>
                    <span>احجز معاد</span>
                  </Link>
                </div>
              )}
            </div>
          )}

          {bookings.map((booking) => (
            <section className={styles.section} key={booking.id}>
              <div className={styles.head}>
                <p className={styles.label}>{booking.number || booking.id}</p>
                <span className={styles.headCount}>{statusLabel(booking.status)}</span>
              </div>
              <div className={styles.sheetRow}>
                <span className={styles.sheetKey}>الخدمة</span>
                <span className={styles.sheetVal}>{booking.serviceName}</span>
              </div>
              <div className={styles.sheetRow}>
                <span className={styles.sheetKey}>المكان</span>
                <span className={styles.sheetVal}>
                  {booking.venueName}
                  {booking.address ? ` · ${booking.address}` : ''}
                </span>
              </div>
              <div className={styles.sheetRow}>
                <span className={styles.sheetKey}>المعاد</span>
                <span className={styles.sheetVal}>
                  {booking.dateLabel} · {booking.timeLabel}
                </span>
              </div>
              {booking.specialistName && (
                <div className={styles.sheetRow}>
                  <span className={styles.sheetKey}>المتخصص</span>
                  <span className={styles.sheetVal}>{booking.specialistName}</span>
                </div>
              )}
              <div className={styles.sheetRow}>
                <span className={styles.sheetKey}>السعر</span>
                <span className={styles.sheetVal}>{formatPrice(booking.priceEgp)}</span>
              </div>
              <div className={styles.sheetRow}>
                <span className={styles.sheetKey}>الدفع</span>
                <span className={styles.sheetVal}>
                  {paymentLabel(booking.paymentChoice)}
                  {booking.remainingEgp > 0 ? ` · الباقي ${formatPrice(booking.remainingEgp)}` : ''}
                </span>
              </div>
            </section>
          ))}
        </div>
      </section>
    </BoldChrome>
  );
}
