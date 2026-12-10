'use client';

import Link from 'next/link';
import { browserCatalog } from '@/lib/catalog';
import type { BoldPalette } from '@/design/bold/palettes';
import { arabicDigits, formatCount } from '../../domain/format';
import type { Category, Product } from '../../domain/product';
import { useLive } from '../useLive';
import { BoldProductCard } from './BoldProductCard';
import { BoldShell } from './BoldShell';
import styles from '@/design/bold/site.module.css';

type Props = {
  storeName: string;
  category: Category;
  products: Product[];
  palette: BoldPalette;
};

/** One category: the owner's products, in the order the API returns them. */
export function BoldCategory({ storeName, category, products, palette }: Props) {
  const live = useLive<Product[]>(
    products,
    `category:${category.id}`,
    () => browserCatalog().productsInCategory(category.id),
    (fresh) => fresh.length > 0,
  );

  return (
    <BoldShell storeName={storeName} palette={palette} marquee={[category.name, storeName]}>
      <section className={styles.stage}>
        <div className={styles.block}>
          <h1 className={styles.display}>{category.name}</h1>
          <p className={styles.blockSub}>
            {arabicDigits(String(live.length))} منتج
            {category.subtitle ? ` · ${category.subtitle}` : ''}
          </p>
          <Link className={styles.backLink} href="/store/">
            كل الأقسام
          </Link>
        </div>

        <div className={styles.flow}>
          <div className={styles.head}>
            <p className={styles.label}>المنتجات</p>
            <span className={styles.headCount}>{formatCount(live.length)}</span>
          </div>
          <div className={styles.grid}>
            {live.map((product) => (
              <BoldProductCard key={product.id} product={product} />
            ))}
          </div>
        </div>
      </section>
    </BoldShell>
  );
}
