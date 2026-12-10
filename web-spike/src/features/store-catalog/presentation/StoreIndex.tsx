import type { ReactNode } from 'react';
import type { Category, Product } from '../domain/product';
import { ProductRow } from './ProductRow';
import { arabicDigits } from '../domain/format';
import styles from './StoreIndex.module.css';

type Props = {
  storeName: string;
  sections: Array<{ category: Category; products: Product[] }>;
  footer?: ReactNode;
};

/** The store front: every category the app has, as hairline rows. */
export function StoreIndex({ storeName, sections, footer }: Props) {
  return (
    <div className={styles.page}>
      <header className={styles.header}>
        <p className={styles.kicker}>المتجر</p>
        <h1 className={styles.name}>{storeName}</h1>
      </header>

      <main className={styles.main}>
        {sections.map(({ category, products }) => (
          <section key={category.id} className={styles.section}>
            <div className={styles.sectionHead}>
              <h2 className={styles.sectionTitle}>{category.name}</h2>
              <span className={styles.count}>{arabicDigits(String(products.length))} منتج</span>
            </div>
            {category.subtitle && <p className={styles.subtitle}>{category.subtitle}</p>}
            <div className={styles.rows}>
              {products.map((product) => (
                <ProductRow key={product.id} product={product} />
              ))}
            </div>
          </section>
        ))}
        {footer}
      </main>
    </div>
  );
}
