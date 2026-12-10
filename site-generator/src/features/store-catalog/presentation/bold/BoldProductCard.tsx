'use client';

import Link from 'next/link';
import { formatCount, formatPrice } from '../../domain/format';
import type { Product } from '../../domain/product';
import { paths } from '@/lib/paths';
import styles from '@/design/bold/site.module.css';

/** One product in a grid, on the home page and on a category page. */
export function BoldProductCard({ product, href }: { product: Product; href?: string }) {
  return (
    <Link className={styles.card} href={href ?? paths.product(product.id)}>
      {product.imageUrl ? (
        // eslint-disable-next-line @next/next/no-img-element
        <img className={styles.cardImage} src={product.imageUrl} alt="" />
      ) : (
        <div className={styles.cardImage} aria-hidden="true" />
      )}
      {product.discountPercent !== null && product.discountPercent > 0 && (
        <span className={styles.badge}>−{formatCount(product.discountPercent)}٪</span>
      )}
      <span className={styles.cardBody}>
        <span className={styles.cardName}>{product.name}</span>
        <span className={styles.cardPrice}>
          {formatPrice(product.price)}
          {product.oldPrice !== null && <span className={styles.cardOld}>{formatPrice(product.oldPrice)}</span>}
        </span>
      </span>
    </Link>
  );
}
