'use client';

import Link from 'next/link';
import { useEffect, useState } from 'react';
import { arabicDigits, formatPrice } from '@/features/store-catalog/domain/format';
import { ChevronIcon, MinusIcon, PlusIcon } from '@/features/store-catalog/presentation/icons';
import productStyles from '@/features/store-catalog/presentation/ProductDetail.module.css';
import { browserCart } from '@/lib/catalog';
import { emptyCart, type Cart } from '../domain/cart';

/** The cart screen: what is in it, what it costs, and the way back to the store. */
export function CartView() {
  const [cart, setCart] = useState<Cart>(emptyCart);
  const [state, setState] = useState<'loading' | 'ready' | 'failed'>('loading');

  useEffect(() => {
    browserCart()
      .cart()
      .then((fresh) => {
        setCart(fresh);
        setState('ready');
      })
      .catch(() => setState('failed'));
  }, []);

  const change = async (entryId: string, quantity: number) => {
    try {
      setCart(quantity <= 0 ? await browserCart().remove(entryId) : await browserCart().changeQuantity(entryId, quantity));
    } catch {
      setState('failed');
    }
  };

  return (
    <div className={productStyles.page}>
      <header className={productStyles.bar}>
        <Link className={productStyles.back} href="/" aria-label="رجوع">
          <ChevronIcon />
        </Link>
        <span className={productStyles.barTitle}>السلة</span>
      </header>

      <div className={productStyles.body}>
        <main className={productStyles.main}>
          {state === 'loading' && <p className={productStyles.description}>بنجيب سلتك…</p>}
          {state === 'failed' && (
            <p className={productStyles.description}>مش قادرين نوصل للسلة دلوقتي. جرّب تاني.</p>
          )}

          {state === 'ready' && cart.entries.length === 0 && (
            <p className={productStyles.description}>السلة فاضية.</p>
          )}

          {state === 'ready' &&
            cart.entries.map((entry) => (
              <div key={entry.id} className={productStyles.relatedRow}>
                {entry.imageUrl ? (
                  <img className={productStyles.relatedThumb} src={entry.imageUrl} alt="" loading="lazy" />
                ) : (
                  <span className={productStyles.relatedThumb} aria-hidden />
                )}
                <span className={productStyles.relatedText}>
                  <span className={productStyles.relatedName}>{entry.name}</span>
                  <span className={productStyles.relatedPrice}>
                    {formatPrice(entry.unitPrice)}
                    {entry.sizeLabel ? ` · مقاس ${entry.sizeLabel}` : ''}
                    {entry.colorLabel ? ` · ${entry.colorLabel}` : ''}
                  </span>
                </span>
                <span className={productStyles.stepper} dir="ltr">
                  <button
                    type="button"
                    className={productStyles.stepButton}
                    aria-label="أنقص الكمية"
                    onClick={() => change(entry.id, entry.quantity - 1)}
                  >
                    <MinusIcon />
                  </button>
                  <span className={productStyles.stepValue}>{arabicDigits(String(entry.quantity))}</span>
                  <button
                    type="button"
                    className={productStyles.stepButton}
                    aria-label="زد الكمية"
                    onClick={() => change(entry.id, entry.quantity + 1)}
                  >
                    <PlusIcon />
                  </button>
                </span>
              </div>
            ))}

          {state === 'ready' && cart.entries.length > 0 && (
            <p className={productStyles.sectionTitle} style={{ marginTop: 20 }}>
              الإجمالي: {formatPrice(cart.total)} · {arabicDigits(String(cart.itemCount))} قطعة
            </p>
          )}

          <p style={{ marginTop: 20 }}>
            <Link href="/" className={productStyles.sectionTitle} style={{ color: 'var(--color-action)' }}>
              كمّل تسوق
            </Link>
          </p>
        </main>
      </div>
    </div>
  );
}
