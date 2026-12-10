'use client';

import { useEffect, useState } from 'react';
import type { BoldPalette } from '@/design/bold/palettes';
import { BoldChrome } from '@/components/bold/BoldChrome';
import { arabicDigits } from '@/lib/format';
import { browserCoupons } from '@/lib/catalog';
import { emptyWallet, type Coupon, type CouponWallet } from '../../domain/coupon';
import styles from '@/design/bold/site.module.css';

type Props = { storeName: string; baked: CouponWallet; palette: BoldPalette };

const TIMEOUT_MS = 8000;

/** The coupons this person holds, and the ones that are done. */
export function BoldCouponsPage({ storeName, baked, palette }: Props) {
  const [wallet, setWallet] = useState<CouponWallet>(baked);
  const [state, setState] = useState<'loading' | 'ready' | 'failed'>('loading');

  useEffect(() => {
    let active = true;
    const timer = setTimeout(() => {
      if (active) setState('failed');
    }, TIMEOUT_MS);
    browserCoupons()
      .wallet()
      .then((fresh) => {
        if (!active) return;
        setWallet(fresh);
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

  const empty = wallet.available.length === 0 && wallet.past.length === 0;

  const row = (coupon: Coupon) => (
    <div className={styles.catRow} key={`${coupon.code}-${coupon.state}`}>
      <span className={styles.catName}>{coupon.code || coupon.title}</span>
      <span className={styles.catMeta}>
        {[coupon.title, coupon.validityLabel, coupon.terms].filter(Boolean).join(' · ')}
      </span>
    </div>
  );

  return (
    <BoldChrome storeName={storeName} palette={palette} marquee={['كوبوناتي', storeName]} cartCount={0}>
      <section className={styles.stage}>
        <div className={styles.column}>
          <aside className={styles.aside}>
            <p className={styles.label}>الحساب</p>
            <h1 className={`${styles.masthead} ${styles.mastheadHome}`}>كوبوناتي</h1>
            <p className={styles.blockSub}>
              {wallet.available.length > 0
                ? `${arabicDigits(String(wallet.available.length))} كوبون شغّال`
                : 'كل كوبون يوصلك هتلاقيه هنا بصلاحيته.'}
            </p>
          </aside>
        </div>

        <div className={styles.flow}>
          {state === 'loading' && <p className={styles.empty}>…</p>}

          {state === 'failed' && (
            <div className={styles.emptyState}>
              <h2 className={styles.emptyTitle}>مش قادرين نجيب الكوبونات دلوقتي</h2>
              <p className={styles.emptyBody}>جرّب تحديث الصفحة بعد شوية.</p>
              <div className={styles.emptyActions}>
                <button className={styles.primary} type="button" onClick={() => window.location.reload()}>
                  <span>جرّب تاني</span>
                </button>
              </div>
            </div>
          )}

          {state === 'ready' && empty && (
            <div className={styles.emptyState}>
              <h2 className={styles.emptyTitle}>مفيش كوبونات</h2>
              <p className={styles.emptyBody}>
                الكوبونات بتظهر هنا أول ما المتجر يبعتهالك، وتقدر تستخدمها في السلة.
              </p>
            </div>
          )}

          {wallet.available.length > 0 && (
            <section className={styles.section}>
              <div className={styles.head}>
                <p className={styles.label}>شغّالة</p>
                <span className={styles.headCount}>
                  {arabicDigits(String(wallet.available.length))}
                </span>
              </div>
              {wallet.available.map(row)}
            </section>
          )}

          {wallet.past.length > 0 && (
            <section className={styles.section}>
              <div className={styles.head}>
                <p className={styles.label}>خلصت</p>
                <span className={styles.headCount}>{arabicDigits(String(wallet.past.length))}</span>
              </div>
              {wallet.past.map(row)}
            </section>
          )}
        </div>
      </section>
    </BoldChrome>
  );
}
