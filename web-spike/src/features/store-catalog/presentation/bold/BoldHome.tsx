'use client';

import Link from 'next/link';
import { browserCatalog } from '@/lib/catalog';
import type { BoldPalette } from '@/design/bold/palettes';
import { arabicDigits, formatCount, formatPrice } from '../../domain/format';
import type { Category, Product, StoreHome } from '../../domain/product';
import { paths } from '@/lib/paths';
import { useLive } from '../useLive';
import { BoldProductCard } from './BoldProductCard';
import { BoldShell } from './BoldShell';
import styles from '@/design/bold/site.module.css';

type Props = {
  storeName: string;
  categories: Category[];
  flash: Product[];
  /** The catalogue the build baked, if it baked one. Empty on a runtime build. */
  products: Product[];
  palette: BoldPalette;
};

/** The store's front page: the categories the owner arranged, then the flash block. */
export function BoldHome({ storeName, categories, flash, products, palette }: Props) {
  const built: StoreHome = { storeName, categories, flashProducts: flash, newProducts: [], featuredProducts: [] };
  const live = useLive<StoreHome>(
    built,
    'store-home',
    () => browserCatalog().home(),
    (fresh) => fresh.categories.length > 0,
  );

  const shownCategories = live.categories.length > 0 ? live.categories : categories;
  const shownFlash = live.flashProducts.length > 0 ? live.flashProducts : flash;

  // Everything the home page can reach, from the rails the API answers with and
  // the catalogue the build baked, each product once. The offers rail is a
  // subset of this: a product the store flagged as new, or featured, or that
  // simply exists in a category, belongs on the front page too, and a store
  // whose home showed only its discounted items hid the rest of itself.
  const everything: Product[] = [];
  const seenIds = new Set<string>();
  for (const product of [...products, ...live.flashProducts, ...live.newProducts, ...live.featuredProducts]) {
    if (seenIds.has(product.id)) continue;
    seenIds.add(product.id);
    everything.push(product);
  }
  const flashIds = new Set(shownFlash.map((product) => product.id));
  const shownRest = everything.filter((product) => !flashIds.has(product.id));
  const name = live.storeName || storeName;
  const totalProducts = shownCategories.reduce((sum, category) => sum + category.productCount, 0);
  const biggest = [...shownCategories].sort((a, b) => b.productCount - a.productCount)[0];

  // The strongest discount in the block the API already calls flash, then the
  // block's first product. Both come from the catalogue; nothing is made up.
  const discounted = shownFlash
    .filter((product) => product.discountPercent !== null && product.discountPercent > 0)
    .sort((a, b) => (b.discountPercent ?? 0) - (a.discountPercent ?? 0));
  const featured = discounted[0] ?? shownFlash[0];

  return (
    <BoldShell
      storeName={name}
      palette={palette}
      marquee={[name, ...shownCategories.map((category) => category.name)]}
    >
      <section className={styles.stage}>
        <div className={styles.column}>
          <aside className={styles.aside}>
            <p className={styles.label}>المتجر</p>
            <h1 className={`${styles.masthead} ${styles.mastheadHome}`}>{name}</h1>
            <p className={styles.blockSub}>
              {arabicDigits(String(shownCategories.length))} أقسام ·{' '}
              {arabicDigits(String(totalProducts))} منتج
            </p>

          </aside>

          <div className={styles.asideExtra}>
            {featured && (
              <Link className={styles.featured} href={paths.product(featured.id)}>
                {featured.imageUrl ? (
                  // eslint-disable-next-line @next/next/no-img-element
                  <img className={styles.featuredImage} src={featured.imageUrl} alt="" />
                ) : (
                  <div className={styles.featuredImage} aria-hidden="true" />
                )}
                <span className={styles.featuredBody}>
                  <span className={styles.featuredLabel}>
                    {featured.discountPercent !== null && featured.discountPercent > 0
                      ? `أقوى خصم · −${formatCount(featured.discountPercent)}٪`
                      : 'من العروض'}
                  </span>
                  <span className={styles.featuredName}>{featured.name}</span>
                  <span className={styles.featuredPrice}>
                    {formatPrice(featured.price)}
                    {featured.oldPrice !== null && (
                      <span className={styles.cardOld}>{formatPrice(featured.oldPrice)}</span>
                    )}
                  </span>
                </span>
              </Link>
            )}

            <dl className={styles.facts}>
              <div className={styles.fact}>
                <dt>الأقسام</dt>
                <dd className={styles.factValue}>{arabicDigits(String(shownCategories.length))}</dd>
              </div>
            <div className={styles.fact}>
              <dt>المنتجات</dt>
              <dd className={styles.factValue}>{formatCount(totalProducts)}</dd>
            </div>
            <div className={styles.fact}>
              <dt>في العروض</dt>
              <dd className={styles.factValue}>{arabicDigits(String(shownFlash.length))}</dd>
            </div>
            {biggest && (
              <div className={styles.fact}>
                <dt>أكبر قسم</dt>
                <dd className={styles.factValue}>
                  {biggest.name} · {formatCount(biggest.productCount)}
                </dd>
              </div>
            )}
          </dl>
          </div>
        </div>

        <div className={styles.flow}>
          <div className={styles.head}>
            <p className={styles.label}>الأقسام</p>
            <span className={styles.headCount}>{arabicDigits(String(shownCategories.length))}</span>
          </div>
          <div className={styles.catGrid}>
            {shownCategories.map((category) => (
              <Link className={styles.catCard} key={category.id} href={paths.category(category.id)}>
                {category.imageUrl && (
                  // eslint-disable-next-line @next/next/no-img-element
                  <img className={styles.catCardImage} src={category.imageUrl} alt="" />
                )}
                <span className={styles.catCardScrim} aria-hidden="true" />
                <span className={styles.catCardBody}>
                  <span className={styles.catCardName}>{category.name}</span>
                  <span className={styles.catCardMeta}>{formatCount(category.productCount)} منتج</span>
                </span>
              </Link>
            ))}
          </div>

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

          {shownRest.length > 0 && (
            <div className={styles.section}>
              <div className={styles.head}>
                <p className={styles.label}>من المنتجات</p>
                <span className={styles.headCount}>{arabicDigits(String(shownRest.length))}</span>
              </div>
              <div className={styles.grid}>
                {shownRest.map((product) => (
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
