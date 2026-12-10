'use client';

import Link from 'next/link';
import type { BoldPalette } from '@/design/bold/palettes';
import { formatCount } from '@/features/store-catalog/domain/format';
import { BoldProductCard } from '@/features/store-catalog/presentation/bold/BoldProductCard';
import { BoldShell } from '@/features/store-catalog/presentation/bold/BoldShell';
import { paths } from '@/lib/paths';
import { useSearchPage } from '../useSearchPage';
import styles from '@/design/bold/site.module.css';

type Props = { storeName: string; palette: BoldPalette };

/**
 * Search: what the reader typed, what the store answered with, and the way
 * back when the answer is nothing or does not arrive.
 *
 * The field in the header is the site's search box; this page also carries one
 * of its own, because a page whose whole job is a query is a page with a field
 * on it, not a sentence telling you to go and find one.
 */
export function BoldSearchPage({ storeName, palette }: Props) {
  const { query, products, state, retry } = useSearchPage();
  const typed = query.trim();

  const field = (
    <form className={styles.searchBody} action={paths.search ?? undefined} role="search">
      <input
        className={styles.input}
        type="search"
        name="q"
        defaultValue={typed}
        placeholder="اسم منتج أو ماركة"
        aria-label="دوّر في المتجر"
      />
      <button className={styles.searchGo} type="submit">
        دوّر
      </button>
    </form>
  );

  return (
    <BoldShell storeName={storeName} palette={palette} marquee={['بحث', storeName]}>
      <section className={styles.stage}>
        <div className={styles.column}>
          <aside className={styles.aside}>
            <p className={styles.label}>بحث</p>
            <h1 className={styles.masthead}>دوّر في المتجر</h1>
            <p className={styles.blockSub}>
              {state === 'ready' && typed !== ''
                ? `${formatCount(products.length)} نتيجة لـ «${typed}»`
                : 'اكتب اسم منتج أو ماركة، وهنجيب لك اللي عندنا.'}
            </p>
            {paths.home && (
              <Link className={styles.backLink} href={paths.home}>
                كل الأقسام
              </Link>
            )}
          </aside>
        </div>

        <div className={styles.flow}>
          {state === 'idle' && (
            <>
              <div className={styles.head}>
                <p className={styles.label}>الكلمة</p>
              </div>
              {field}
              <p className={styles.sheetNote}>
                البحث بيشتغل على منتجات المتجر كلها، مش على قسم واحد.
              </p>
            </>
          )}

          {state === 'loading' && <p className={styles.empty}>بندوّر على «{typed}»…</p>}

          {state === 'failed' && (
            <div className={styles.emptyState}>
              <h2 className={styles.emptyTitle}>البحث ما وصلش دلوقتي</h2>
              <p className={styles.emptyBody}>الطلب أخد وقت أطول من اللازم. جرّب تاني.</p>
              <div className={styles.emptyActions}>
                <button className={styles.primary} type="button" onClick={retry}>
                  <span>جرّب تاني</span>
                </button>
              </div>
            </div>
          )}

          {state === 'ready' && products.length === 0 && (
            <div className={styles.emptyState}>
              <h2 className={styles.emptyTitle}>مفيش حاجة اسمها «{typed}»</h2>
              <p className={styles.emptyBody}>
                جرّب كلمة أقصر، أو شوف الأقسام كلها واختار من اللي عندنا.
              </p>
              {paths.home && (
                <div className={styles.emptyActions}>
                  <Link className={styles.primary} href={paths.home}>
                    <span>اتفرج على الأقسام</span>
                  </Link>
                </div>
              )}
            </div>
          )}

          {state === 'ready' && products.length > 0 && (
            <>
              <div className={styles.head}>
                <p className={styles.label}>النتايج</p>
                <span className={styles.headCount}>{formatCount(products.length)}</span>
              </div>
              <div className={styles.grid}>
                {products.map((product) => (
                  <BoldProductCard key={product.id} product={product} />
                ))}
              </div>
            </>
          )}
        </div>
      </section>
    </BoldShell>
  );
}
