'use client';

import Link from 'next/link';
import { useState, type CSSProperties } from 'react';
import { formatCount, formatPrice, arabicDigits } from '../../domain/format';
import type { Product } from '../../domain/product';
import { useLiveProduct } from '../useLiveProduct';
import { useCart } from '@/features/store-cart/presentation/useCart';
import { paths } from '@/lib/paths';
import { useRuntimePalette } from '../useRuntimePalette';
import { boldCssVariables } from '@/design/bold/tokens';
import type { BoldPalette } from '@/design/bold/palettes';
import styles from './BoldProduct.module.css';

type Props = {
  product: Product;
  related: Product[];
  storeName: string;
  /** Colour only. The layout is identical for every palette. */
  palette: BoldPalette;
  /**
   * Where this page's own links go. The direction demos keep the defaults;
   * the store site points them at its own pages.
   */
  links?: { cart?: string; productPrefix?: string };
  /** The left half of the footer line. */
  footerLeft?: string;
};

/**
 * Direction 2: colour blocks, oversized type, motion. Its own token set,
 * applied at this boundary; nothing inherited from the app or direction 1.
 */
export function BoldProduct({ product: initial, related, storeName, palette, links, footerLeft }: Props) {
  const product = useLiveProduct(initial);
  const shownPalette = useRuntimePalette(palette);
  const cartHref = links?.cart ?? paths.cart;
  const productHref = (id: string) => `${links?.productPrefix ?? '/bold/product/'}${id}/`;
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
    <div className={styles.page} style={boldCssVariables(shownPalette) as CSSProperties}>
      <header className={styles.bar}>
        <span className={styles.wordmark}>{storeName}</span>
        {cartHref && (
          <Link className={styles.cartPill} href={cartHref}>
            السلة {count > 0 ? arabicDigits(String(count)) : ''}
          </Link>
        )}
      </header>

      <div className={styles.marquee} aria-hidden="true">
        <div className={styles.track}>
          {[0, 1].map((copy) => (
            <span className={styles.trackSet} key={copy}>
              {Array.from({ length: 4 }).map((_, i) => (
                <span className={styles.trackItem} key={i}>
                  {product.brand || storeName}
                  <span className={styles.asterisk}>✳</span>
                </span>
              ))}
            </span>
          ))}
        </div>
      </div>

      <figure className={styles.hero}>
        {product.imageUrl ? (
          // eslint-disable-next-line @next/next/no-img-element
          <img className={styles.image} src={product.imageUrl} alt={product.name} />
        ) : (
          <div className={styles.imageBlank} aria-hidden="true" />
        )}
        {product.discountPercent !== null && product.discountPercent > 0 && (
          <span className={styles.badge}>−{formatCount(product.discountPercent)}٪</span>
        )}
      </figure>

      {/* On a phone this wrapper is display:contents, so the flow is unchanged. */}
      <div className={styles.info}>
      <section className={styles.acidBlock}>
        <h1 className={styles.title}>{product.name}</h1>
        <p className={styles.sub}>
          {formatCount(product.ratingCount)} تقييم · بيع {formatCount(product.soldCount)}
        </p>
      </section>

      <section className={styles.priceBlock}>
        <div>
          <p className={styles.priceLabel}>السعر</p>
          <p className={styles.price}>{formatPrice(product.price)}</p>
        </div>
        {product.oldPrice !== null && (
          <p className={styles.oldPrice}>{formatPrice(product.oldPrice)}</p>
        )}
      </section>

      {product.sizes.length > 0 && (
        <section className={styles.picker}>
          <p className={styles.pickerLabel}>المقاس</p>
          <div className={styles.pills}>
            {product.sizes.map((option) => (
              <button
                key={option}
                type="button"
                className={option === size ? `${styles.pill} ${styles.pillOn}` : styles.pill}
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
        <section className={styles.picker}>
          <p className={styles.pickerLabel}>اللون</p>
          <div className={styles.pills}>
            {product.colors.map((option) => (
              <button
                key={option}
                type="button"
                className={option === color ? `${styles.pill} ${styles.pillOn}` : styles.pill}
                onClick={() => setColor(option)}
                aria-pressed={option === color}
              >
                {option}
              </button>
            ))}
          </div>
        </section>
      )}

      {product.description && (
        <section className={styles.copy}>
          <p className={styles.body}>{product.description}</p>
        </section>
      )}

      {related.length > 0 && (
        <section className={styles.related}>
          <p className={styles.pickerLabel}>كمان من المتجر</p>
          <div className={styles.rail}>
            {related.slice(0, 6).map((item) => (
              <Link key={item.id} className={styles.card} href={productHref(item.id)}>
                {item.imageUrl ? (
                  // eslint-disable-next-line @next/next/no-img-element
                  <img className={styles.cardImage} src={item.imageUrl} alt="" />
                ) : (
                  <div className={styles.cardImage} aria-hidden="true" />
                )}
                <span className={styles.cardName}>{item.name}</span>
                <span className={styles.cardPrice}>{formatPrice(item.price)}</span>
              </Link>
            ))}
          </div>
        </section>
      )}

      {cartHref && (
        <div className={styles.dock}>
          <button className={styles.dockButton} type="button" onClick={onAdd} disabled={busy}>
            <span>{added ? 'في السلة ✓' : busy ? '…' : 'أضف للسلة'}</span>
            <span className={styles.dockPrice}>{formatPrice(product.price)}</span>
          </button>
        </div>
      )}

      </div>

      <footer className={styles.foot}>
        <span>{footerLeft ?? 'الاتجاه الثاني · جسور'}</span>
        {paths.designs && (
          <Link className={styles.footLink} href={paths.designs}>
            الاتجاه الأول
          </Link>
        )}
      </footer>
    </div>
  );
}
