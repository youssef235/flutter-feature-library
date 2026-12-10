'use client';

import Link from 'next/link';
import { useEffect, useState } from 'react';
import type { BoldPalette } from '@/design/bold/palettes';
import { BoldChrome } from '@/components/bold/BoldChrome';
import { arabicDigits, formatPrice, formatRating } from '@/lib/format';
import { paths } from '@/lib/paths';
import { browserFavorites } from '@/lib/catalog';
import { noFavorites, type Favorite } from '../../domain/favorite';
import styles from '@/design/bold/site.module.css';

type Props = { storeName: string; baked: Favorite[]; palette: BoldPalette };

const TIMEOUT_MS = 8000;

/** What the person saved, with the way back to it. */
export function BoldFavoritesPage({ storeName, baked, palette }: Props) {
  const [items, setItems] = useState<Favorite[]>(baked);
  const [state, setState] = useState<'loading' | 'ready' | 'failed'>('loading');

  useEffect(() => {
    let active = true;
    const timer = setTimeout(() => {
      if (active) setState('failed');
    }, TIMEOUT_MS);
    browserFavorites()
      .list()
      .then((fresh) => {
        if (!active) return;
        setItems(fresh);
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
    <BoldChrome storeName={storeName} palette={palette} marquee={['المفضلة', storeName]} cartCount={0}>
      <section className={styles.stage}>
        <div className={styles.column}>
          <aside className={styles.aside}>
            <p className={styles.label}>الحساب</p>
            <h1 className={`${styles.masthead} ${styles.mastheadHome}`}>المفضلة</h1>
            <p className={styles.blockSub}>
              {items.length > 0
                ? `${arabicDigits(String(items.length))} حاجة محفوظة`
                : 'كل حاجة تحفظها هتلاقيها هنا، بأسعارها.'}
            </p>
          </aside>
        </div>

        <div className={styles.flow}>
          {state === 'loading' && <p className={styles.empty}>…</p>}

          {state === 'failed' && (
            <div className={styles.emptyState}>
              <h2 className={styles.emptyTitle}>مش قادرين نجيب المفضلة دلوقتي</h2>
              <p className={styles.emptyBody}>جرّب تحديث الصفحة بعد شوية.</p>
              <div className={styles.emptyActions}>
                <button className={styles.primary} type="button" onClick={() => window.location.reload()}>
                  <span>جرّب تاني</span>
                </button>
              </div>
            </div>
          )}

          {state === 'ready' && items.length === 0 && (
            <div className={styles.emptyState}>
              <h2 className={styles.emptyTitle}>مفيش حاجة محفوظة</h2>
              <p className={styles.emptyBody}>
                لما تحفظ منتج من المتجر، هتلاقيه هنا ترجع له في أي وقت.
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
            items.map((item) => (
              <Link
                className={styles.catRow}
                key={item.itemId}
                href={paths.product ? paths.product(item.itemId) : paths.home}
              >
                <span className={styles.catName}>{item.itemName}</span>
                <span className={styles.catMeta}>
                  {formatPrice(item.price)}
                  {item.rating > 0 ? ` · ${formatRating(item.rating)}` : ''}
                </span>
              </Link>
            ))}
        </div>
      </section>
    </BoldChrome>
  );
}
