'use client';

import Link from 'next/link';
import { useState, type CSSProperties } from 'react';
import { formatCount, formatPrice, formatRating, arabicDigits } from '../../domain/format';
import type { Product } from '../../domain/product';
import { useLiveProduct } from '../useLiveProduct';
import { useCart } from '@/features/store-cart/presentation/useCart';
import { editorialCssVariables } from '@/design/editorial/tokens';
import styles from './EditorialProduct.module.css';

type Props = { product: Product; related: Product[]; storeName: string };

/**
 * Direction 1: editorial and restrained. Paper, hairlines, one display face,
 * no cards and no shadow. Its own token set, applied at this boundary.
 */
export function EditorialProduct({ product: initial, related, storeName }: Props) {
  const product = useLiveProduct(initial);
  const { count, busy, add } = useCart();
  const [size, setSize] = useState<string | null>(product.sizes[0] ?? null);
  const [color, setColor] = useState<string | null>(product.colors[0] ?? null);
  const [added, setAdded] = useState(false);

  async function onAdd() {
    const ok = await add({
      productId: product.id,
      quantity: 1,
      sizeLabel: size ?? undefined,
      colorLabel: color ?? undefined,
    });
    setAdded(ok);
  }

  return (
    <div className={styles.page} style={editorialCssVariables() as CSSProperties}>
      <header className={styles.masthead}>
        <span className={styles.wordmark}>{storeName}</span>
        <Link className={styles.cartLink} href="/cart/">
          السلة{count > 0 ? ` (${arabicDigits(String(count))})` : ''}
        </Link>
      </header>

      <figure className={styles.plate}>
        {product.imageUrl ? (
          // eslint-disable-next-line @next/next/no-img-element
          <img className={styles.image} src={product.imageUrl} alt={product.name} />
        ) : (
          <div className={styles.imageBlank} aria-hidden="true" />
        )}
      </figure>

      <section className={styles.titleBlock}>
        <p className={styles.kicker}>
          {product.brand || storeName}
          {product.isNew ? ' · وصل حديثاً' : ''}
        </p>
        <h1 className={styles.title}>{product.name}</h1>
        <p className={styles.meta}>
          <span>{formatRating(product.rating)}</span>
          <span className={styles.dot} aria-hidden="true" />
          <span>{formatCount(product.ratingCount)} تقييم</span>
          {product.soldCount > 0 && (
            <>
              <span className={styles.dot} aria-hidden="true" />
              <span>بيع {formatCount(product.soldCount)}</span>
            </>
          )}
        </p>
      </section>

      <div className={styles.priceRow}>
        <span className={styles.price}>{formatPrice(product.price)}</span>
        {product.oldPrice !== null && (
          <span className={styles.oldPrice}>{formatPrice(product.oldPrice)}</span>
        )}
        {product.discountPercent !== null && product.discountPercent > 0 && (
          <span className={styles.save}>−{formatCount(product.discountPercent)}٪</span>
        )}
      </div>

      {product.sizes.length > 0 && (
        <section className={styles.choice}>
          <p className={styles.choiceLabel}>المقاس</p>
          <div className={styles.chips}>
            {product.sizes.map((option) => (
              <button
                key={option}
                type="button"
                className={option === size ? `${styles.chip} ${styles.chipOn}` : styles.chip}
                onClick={() => setSize(option)}
                aria-pressed={option === size}
              >
                {option}
              </button>
            ))}
          </div>
        </section>
      )}

      {product.colors.length > 0 && (
        <section className={styles.choice}>
          <p className={styles.choiceLabel}>اللون</p>
          <div className={styles.chips}>
            {product.colors.map((option) => (
              <button
                key={option}
                type="button"
                className={option === color ? `${styles.chip} ${styles.chipOn}` : styles.chip}
                onClick={() => setColor(option)}
                aria-pressed={option === color}
              >
                {option}
              </button>
            ))}
          </div>
        </section>
      )}

      <button className={styles.cta} type="button" onClick={onAdd} disabled={busy}>
        {added ? 'أُضيف إلى السلة' : busy ? 'جارٍ الإضافة…' : 'أضف إلى السلة'}
      </button>

      {product.description && (
        <section className={styles.prose}>
          <p className={styles.choiceLabel}>الوصف</p>
          <p className={styles.body}>{product.description}</p>
        </section>
      )}

      {related.length > 0 && (
        <section className={styles.related}>
          <p className={styles.choiceLabel}>من المجموعة نفسها</p>
          <ul className={styles.relatedList}>
            {related.slice(0, 4).map((item) => (
              <li key={item.id} className={styles.relatedRow}>
                <Link className={styles.relatedLink} href={`/editorial/product/${item.id}/`}>
                  <span className={styles.relatedName}>{item.name}</span>
                  <span className={styles.relatedPrice}>{formatPrice(item.price)}</span>
                </Link>
              </li>
            ))}
          </ul>
        </section>
      )}

      <footer className={styles.colophon}>
        <span>الاتجاه الأول · تحريري</span>
        <Link className={styles.cartLink} href="/designs/">
          الاتجاه الثاني
        </Link>
      </footer>
    </div>
  );
}
