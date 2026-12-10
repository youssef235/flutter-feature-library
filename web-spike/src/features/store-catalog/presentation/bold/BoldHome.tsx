'use client';

import Link from 'next/link';
import { browserCatalog } from '@/lib/catalog';
import type { BoldPalette } from '@/design/bold/palettes';
import { arabicDigits, formatCount } from '../../domain/format';
import type { Category, Product, StoreHome } from '../../domain/product';
import { useLive } from '../useLive';
import { BoldProductCard } from './BoldProductCard';
import { BoldShell } from './BoldShell';
import styles from '@/design/bold/site.module.css';

type Props = {
  storeName: string;
  categories: Category[];
  flash: Product[];
  palette: BoldPalette;
};

/** The store's front page: the categories the owner arranged, then the flash block. */
export function BoldHome({ storeName, categories, flash, palette }: Props) {
  const built: StoreHome = { storeName, categories, flashProducts: flash };
  const live = useLive<StoreHome>(
    built,
    'store-home',
    () => browserCatalog().home(),
    (fresh) => fresh.categories.length > 0,
  );

  const shownCategories = live.categories.length > 0 ? live.categories : categories;
  const shownFlash = live.flashProducts.length > 0 ? live.flashProducts : flash;
  const name = live.storeName || storeName;
  const totalProducts = shownCategories.reduce((sum, category) => sum + category.productCount, 0);

  return (
    <BoldShell
      storeName={name}
      palette={palette}
      marquee={[name, ...shownCategories.map((category) => category.name)]}
    >
      <section className={styles.stage}>
        <div className={styles.block}>
          <h1 className={styles.display}>{name}</h1>
          <p className={styles.blockSub}>
            {arabicDigits(String(shownCategories.length))} أقسام ·{' '}
            {arabicDigits(String(totalProducts))} منتج
          </p>
        </div>

        <div className={styles.flow}>
          <div className={styles.head}>
            <p className={styles.label}>الأقسام</p>
            <span className={styles.headCount}>{arabicDigits(String(shownCategories.length))}</span>
          </div>
          <nav className={styles.catList}>
            {shownCategories.map((category) => (
              <Link className={styles.catRow} key={category.id} href={`/store/category/${category.id}/`}>
                <span className={styles.catName}>{category.name}</span>
                <span className={styles.catMeta}>{formatCount(category.productCount)} منتج</span>
              </Link>
            ))}
          </nav>

          {shownFlash.length > 0 && (
            <div className={styles.section}>
              <div className={styles.head}>
                <p className={styles.label}>عروض</p>
                <span className={styles.headCount}>{arabicDigits(String(shownFlash.length))}</span>
              </div>
              <div className={styles.grid}>
                {shownFlash.map((product) => (
                  <BoldProductCard key={product.id} product={product} />
                ))}
              </div>
            </div>
          )}
        </div>
      </section>
    </BoldShell>
  );
}
