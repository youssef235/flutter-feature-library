'use client';

import Link from 'next/link';
import { useMemo, useState } from 'react';
import { browserCatalog } from '@/lib/catalog';
import type { BoldPalette } from '@/design/bold/palettes';
import { arabicDigits, formatCount, formatPrice } from '../../domain/format';
import type { Category, Product } from '../../domain/product';
import { paths } from '@/lib/paths';
import { useLive } from '../useLive';
import { BoldProductCard } from './BoldProductCard';
import { BoldShell } from './BoldShell';
import styles from '@/design/bold/site.module.css';

type Props = {
  storeName: string;
  category: Category;
  products: Product[];
  /** The other categories the store has, for the column beside the products. */
  siblings: Category[];
  palette: BoldPalette;
};

type Sort = 'listed' | 'price-asc' | 'price-desc' | 'rating' | 'sold';

const sorts: Array<{ id: Sort; label: string }> = [
  { id: 'listed', label: 'ترتيب المتجر' },
  { id: 'price-asc', label: 'الأرخص' },
  { id: 'price-desc', label: 'الأغلى' },
  { id: 'rating', label: 'الأعلى تقييمًا' },
  { id: 'sold', label: 'الأكثر مبيعًا' },
];

type Band = { id: string; label: string; lo: number; hi: number };

/** Three price bands cut from the products actually in this category. */
function bandsOf(products: Product[]): Band[] {
  if (products.length === 0) return [];
  const prices = products.map((product) => product.price);
  const min = Math.min(...prices);
  const max = Math.max(...prices);
  if (min === max) return [];
  const round = (value: number) => Math.round(value / 50) * 50;
  const first = round(min + (max - min) / 3);
  const second = round(min + ((max - min) * 2) / 3);
  return [
    { id: 'low', label: `لحد ${formatPrice(first)}`, lo: min, hi: first },
    { id: 'mid', label: `${formatPrice(first)} – ${formatPrice(second)}`, lo: first, hi: second },
    { id: 'high', label: `فوق ${formatPrice(second)}`, lo: second, hi: max },
  ];
}

/** One category: the owner's products, with the sort, the price bands and the siblings beside them. */
export function BoldCategory({ storeName, category, products, siblings, palette }: Props) {
  const live = useLive<Product[]>(
    products,
    `category:${category.id}`,
    () => browserCatalog().productsInCategory(category.id),
    (fresh) => fresh.length > 0,
  );
  const [sort, setSort] = useState<Sort>('listed');
  const [band, setBand] = useState<string | null>(null);

  const bands = useMemo(() => bandsOf(live), [live]);

  const shown = useMemo(() => {
    const active = bands.find((item) => item.id === band);
    const filtered = active
      ? live.filter((product) => product.price >= active.lo && product.price <= active.hi)
      : live;
    const ordered = [...filtered];
    if (sort === 'price-asc') ordered.sort((a, b) => a.price - b.price);
    if (sort === 'price-desc') ordered.sort((a, b) => b.price - a.price);
    if (sort === 'rating') ordered.sort((a, b) => b.rating - a.rating);
    if (sort === 'sold') ordered.sort((a, b) => b.soldCount - a.soldCount);
    return ordered;
  }, [live, sort, band, bands]);

  return (
    <BoldShell storeName={storeName} palette={palette} marquee={[category.name, storeName]}>
      <section className={styles.stage}>
        <div className={styles.column}>
          <aside className={styles.aside}>
            <p className={styles.label}>قسم</p>
            <h1 className={styles.masthead}>{category.name}</h1>
            <p className={styles.blockSub}>
              {arabicDigits(String(live.length))} منتج
              {category.subtitle ? ` · ${category.subtitle}` : ''}
            </p>
            <Link className={styles.backLink} href={paths.home}>
              كل الأقسام
            </Link>
          </aside>

          <div className={styles.asideExtra}>
            <div className={styles.filter}>
              <p className={styles.filterLabel}>الترتيب</p>
              <div className={styles.filterChips}>
                {sorts.map((option) => (
                  <button
                    key={option.id}
                    type="button"
                    className={sort === option.id ? `${styles.chip} ${styles.chipOn}` : styles.chip}
                    onClick={() => setSort(option.id)}
                    aria-pressed={sort === option.id}
                  >
                    {option.label}
                  </button>
                ))}
              </div>
          </div>

          {bands.length > 0 && (
            <div className={styles.filter}>
              <p className={styles.filterLabel}>السعر</p>
              <div className={styles.filterChips}>
                <button
                  type="button"
                  className={band === null ? `${styles.chip} ${styles.chipOn}` : styles.chip}
                  onClick={() => setBand(null)}
                  aria-pressed={band === null}
                >
                  كل الأسعار
                </button>
                {bands.map((option) => (
                  <button
                    key={option.id}
                    type="button"
                    className={band === option.id ? `${styles.chip} ${styles.chipOn}` : styles.chip}
                    onClick={() => setBand(option.id)}
                    aria-pressed={band === option.id}
                  >
                    {option.label}
                  </button>
                ))}
              </div>
            </div>
          )}

          {siblings.length > 0 && (
            <div className={styles.filter}>
              <p className={styles.filterLabel}>أقسام تانية</p>
              <nav className={styles.sibs}>
                {siblings.map((item) => (
                  <Link className={styles.sib} key={item.id} href={paths.category(item.id)}>
                    <span>{item.name}</span>
                    <span className={styles.sibMeta}>{formatCount(item.productCount)} منتج</span>
                  </Link>
                ))}
              </nav>
            </div>
          )}
          </div>
        </div>

        <div className={styles.flow}>
          <div className={styles.head}>
            <p className={styles.label}>المنتجات</p>
            <span className={styles.headCount}>
              {shown.length === live.length
                ? formatCount(live.length)
                : `${formatCount(shown.length)} من ${formatCount(live.length)}`}
            </span>
          </div>
          <div className={styles.grid}>
            {shown.map((product) => (
              <BoldProductCard key={product.id} product={product} />
            ))}
          </div>
        </div>
      </section>
    </BoldShell>
  );
}
