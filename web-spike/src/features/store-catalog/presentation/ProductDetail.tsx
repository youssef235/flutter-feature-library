'use client';

import Link from 'next/link';
import { useState, type ReactNode } from 'react';
import { formatCount, formatPrice, formatRating, arabicDigits } from '../domain/format';
import type { Product } from '../domain/product';
import { ProductBuyBar } from './ProductBuyBar';
import { ProductMedia } from './ProductMedia';
import { ProductSpecs } from './ProductSpecs';
import { useLiveProduct } from './useLiveProduct';
import { colorSwatch } from './colorSwatch';
import { useCart } from '@/features/store-cart/presentation/useCart';
import { CartIcon, ChevronIcon, StarIcon } from './icons';
import styles from './ProductDetail.module.css';

type Props = {
  product: Product;
  /** Other products from the same category, for the wide layout's side column. */
  related: Product[];
  /** Slot at the end of the page, used by the spike's measurement note. */
  footer?: ReactNode;
};

/**
 * One product, as a page: photo, type, size and colour choice, description,
 * and the pinned buy bar.
 */
export function ProductDetail({ product: initialProduct, related, footer }: Props) {
  const product = useLiveProduct(initialProduct);
  const [sizeChoice, setSizeChoice] = useState<string | null>(null);
  const [colorChoice, setColorChoice] = useState<string | null>(null);
  const size = sizeChoice ?? product.sizes[0] ?? null;
  const color = colorChoice ?? product.colors[0] ?? null;
  const [quantity, setQuantity] = useState(1);
  const [notice, setNotice] = useState<string | null>(null);
  const { count, add } = useCart();

  const addToCart = async () => {
    const added = await add({
      productId: product.id,
      quantity,
      sizeLabel: size ?? undefined,
      colorLabel: color ?? undefined,
    });
    setNotice(added ? 'اتضاف للسلة' : 'مش قادر أضيف للسلة دلوقتي');
    window.setTimeout(() => setNotice(null), 2200);
  };

  return (
    <div className={styles.page}>
      <header className={styles.bar}>
        <Link className={styles.back} href="/" aria-label="رجوع">
          <ChevronIcon />
        </Link>
        <span className={styles.barTitle}>تفاصيل المنتج</span>
        <Link className={styles.cart} href="/cart/" aria-label="السلة">
          <CartIcon />
          {count > 0 && <span className={styles.cartBadge}>{arabicDigits(String(count))}</span>}
        </Link>
      </header>

      <div className={styles.body}>
        <main className={styles.main}>
          <ProductMedia
            name={product.name}
            imageUrl={product.imageUrl}
            discountPercent={product.discountPercent}
            isNew={product.isNew}
          />

          {product.brand && <p className={styles.brand}>{product.brand}</p>}
          <h1 className={styles.name}>{product.name}</h1>

          <div className={styles.rating}>
            <StarIcon />
            <span>
              {formatRating(product.rating)} ({formatCount(product.ratingCount)} تقييم)
            </span>
            <span className={styles.ratingDot} aria-hidden>·</span>
            <span>بيع {formatCount(product.soldCount)}+ مرة</span>
          </div>

          <div className={styles.priceRow}>
            <span className={styles.price}>{formatPrice(product.price)}</span>
            {product.oldPrice && <span className={styles.oldPrice}>{formatPrice(product.oldPrice)}</span>}
            {product.oldPrice && product.oldPrice > product.price && product.discountPercent && (
              <span className={styles.save}>وفّر {formatCount(product.discountPercent)}٪</span>
            )}
          </div>

          {product.sizes.length > 0 && (
            <>
              <hr className={styles.divider} />
              <p className={styles.sectionTitle}>المقاس EU — اختر مقاسك</p>
              <div className={styles.chips}>
                {product.sizes.map((option) => (
                  <button
                    key={option}
                    type="button"
                    className={styles.sizeChip}
                    aria-pressed={size === option}
                    onClick={() => setSizeChoice(option)}
                  >
                    {option}
                  </button>
                ))}
              </div>
            </>
          )}

          {product.colors.length > 0 && (
            <>
              <hr className={styles.divider} />
              <p className={styles.sectionTitle}>
                اللون {color && <span className={styles.colorName}>{color}</span>}
              </p>
              <div className={styles.swatches}>
                {product.colors.map((option) => (
                  <button
                    key={option}
                    type="button"
                    className={styles.colorChip}
                    aria-pressed={color === option}
                    aria-label={option}
                    onClick={() => setColorChoice(option)}
                  >
                    <span className={styles.colorDot} style={{ background: colorSwatch(option) }} />
                  </button>
                ))}
              </div>
            </>
          )}

          {product.description && (
            <>
              <hr className={styles.divider} />
              <p className={styles.sectionTitle}>الوصف</p>
              <p className={styles.description}>{product.description}</p>
            </>
          )}

          {footer}
        </main>

        <aside className={styles.side}>
          <ProductSpecs product={product} related={related} />
        </aside>
      </div>

      <ProductBuyBar
        quantity={quantity}
        total={formatPrice(product.price * quantity)}
        onMinus={() => setQuantity((value) => Math.max(1, value - 1))}
        onPlus={() => setQuantity((value) => value + 1)}
        onAdd={addToCart}
      />

      {notice && <div className={styles.toast}>{notice}</div>}
    </div>
  );
}
