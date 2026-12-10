import Link from 'next/link';
import { formatPrice } from '../domain/format';
import type { Product } from '../domain/product';
import styles from './ProductDetail.module.css';

/** One related product, as a hairline row rather than a card. */
export function ProductRow({ product }: { product: Product }) {
  return (
    <Link className={styles.relatedRow} href={`/product/${product.id}/`}>
      {product.imageUrl ? (
        <img className={styles.relatedThumb} src={product.imageUrl} alt="" loading="lazy" />
      ) : (
        <span className={styles.relatedThumb} aria-hidden />
      )}
      <span className={styles.relatedText}>
        <span className={styles.relatedName}>{product.name}</span>
        <span className={styles.relatedPrice}>{formatPrice(product.price)}</span>
      </span>
    </Link>
  );
}
