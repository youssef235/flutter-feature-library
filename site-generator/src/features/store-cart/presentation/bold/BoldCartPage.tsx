'use client';

import Link from 'next/link';
import { useState } from 'react';
import type { BoldPalette } from '@/design/bold/palettes';
import { arabicDigits, formatPrice } from '@/features/store-catalog/domain/format';
import { BoldShell } from '@/features/store-catalog/presentation/bold/BoldShell';
import { paths } from '@/lib/paths';
import { useCartPage } from '../useCartPage';
import styles from '@/design/bold/site.module.css';

type Props = { storeName: string; palette: BoldPalette };

/** The cart: the lines the customer put there, the coupon, and the totals. */
export function BoldCartPage({ storeName, palette }: Props) {
  const { cart, ready, busy, error, setQuantity, remove, applyCoupon, removeCoupon } = useCartPage();
  const [code, setCode] = useState('');
  const hasEntries = cart.entries.length > 0;
  const options = (entry: { sizeLabel: string; colorLabel: string }): string =>
    [entry.sizeLabel ? `مقاس ${entry.sizeLabel}` : '', entry.colorLabel].filter(Boolean).join(' · ');

  return (
    <BoldShell storeName={storeName} palette={palette} marquee={['السلة', 'توصيل', 'استلام من الفرع']}>
      <section className={styles.stage}>
        <div className={styles.column}>
          <aside className={styles.aside}>
          <p className={styles.label}>السلة</p>
          <h1 className={styles.masthead}>السلة</h1>
          <p className={styles.blockSub}>
            {arabicDigits(String(cart.itemCount))} قطعة · {formatPrice(cart.total)}
          </p>
          {hasEntries && !paths.checkout && (
            <p className={styles.blockSub}>الدفع غير مفعّل في هذا الموقع.</p>
          )}
          {hasEntries && paths.checkout && (
            <Link className={`${styles.primary} ${styles.blockCta}`} href={paths.checkout}>
              <span>إتمام الشراء</span>
              <span className={styles.primaryPrice}>{formatPrice(cart.total)}</span>
            </Link>
          )}
          </aside>

        {hasEntries && (
            <div className={styles.sums}>
              <div className={styles.sumRow}>
                <span>المجموع الفرعي</span>
                <span>{formatPrice(cart.subtotal)}</span>
              </div>
              {cart.seasonDiscount > 0 && (
                <div className={`${styles.sumRow} ${styles.sumRowAccent}`}>
                  <span>خصم تخفيضات الموسم</span>
                  <span>{formatPrice(cart.seasonDiscount)}</span>
                </div>
              )}
              {cart.couponDiscount > 0 && (
                <div className={`${styles.sumRow} ${styles.sumRowAccent}`}>
                  <span>خصم الكود</span>
                  <span>{formatPrice(cart.couponDiscount)}</span>
                </div>
              )}
              <div className={styles.sumRow}>
                <span>الشحن</span>
                <span>
                  {cart.needsCity
                    ? 'بعد اختيار المدينة'
                    : cart.shippingCost === 0
                      ? 'مجاني'
                      : formatPrice(cart.shippingCost)}
                </span>
              </div>
              <div className={`${styles.sumRow} ${styles.sumRowTotal}`}>
                <span>الإجمالي</span>
                <span>{formatPrice(cart.total)}</span>
              </div>
            </div>
        )}
        </div>

        <div className={styles.flow}>
          {!ready && <p className={styles.empty}>…</p>}
          {ready && !hasEntries && <p className={styles.empty}>السلة فاضية</p>}

          {hasEntries && (
            <>
              <div className={styles.head}>
                <p className={styles.label}>المنتجات</p>
                <span className={styles.headCount}>{arabicDigits(String(cart.itemCount))} قطعة</span>
              </div>

              <div className={styles.entries}>
                {cart.entries.map((entry) => (
                  <article className={styles.entry} key={entry.id}>
                    {entry.imageUrl ? (
                      // eslint-disable-next-line @next/next/no-img-element
                      <img className={styles.entryImage} src={entry.imageUrl} alt="" />
                    ) : (
                      <div className={styles.entryImage} aria-hidden="true" />
                    )}
                    <div className={styles.entryBody}>
                      <p className={styles.entryName}>{entry.name}</p>
                      <p className={styles.entryMeta}>{options(entry) || '—'}</p>
                      <div className={styles.qty}>
                        <button
                          className={styles.qtyBtn}
                          type="button"
                          onClick={() => void setQuantity(entry.id, entry.quantity - 1)}
                          disabled={busy || entry.quantity <= 1}
                          aria-label="أقل"
                        >
                          −
                        </button>
                        <span className={styles.qtyValue}>{arabicDigits(String(entry.quantity))}</span>
                        <button
                          className={styles.qtyBtn}
                          type="button"
                          onClick={() => void setQuantity(entry.id, entry.quantity + 1)}
                          disabled={busy}
                          aria-label="أكتر"
                        >
                          +
                        </button>
                      </div>
                    </div>
                    <div className={styles.entryEnd}>
                      <span className={styles.entryTotal}>{formatPrice(entry.lineTotal)}</span>
                      <button
                        className={styles.remove}
                        type="button"
                        onClick={() => void remove(entry.id)}
                        disabled={busy}
                      >
                        شيل
                      </button>
                    </div>
                  </article>
                ))}
              </div>

              <form
                className={styles.coupon}
                onSubmit={(event) => {
                  event.preventDefault();
                  const trimmed = code.trim();
                  if (!trimmed) return;
                  void applyCoupon(trimmed);
                  setCode('');
                }}
              >
                <input
                  className={styles.input}
                  value={code}
                  onChange={(event) => setCode(event.target.value)}
                  placeholder="كود الخصم"
                  aria-label="كود الخصم"
                />
                <button className={styles.pill} type="submit" disabled={busy || code.trim().length === 0}>
                  تطبيق
                </button>
              </form>

              {cart.couponCode && (
                <p className={styles.couponOn}>
                  الكود {cart.couponCode}
                  <button className={styles.remove} type="button" onClick={() => void removeCoupon()} disabled={busy}>
                    شيله
                  </button>
                </p>
              )}

            </>
          )}

          {error && <p className={styles.error}>{error}</p>}
        </div>

      </section>

      {hasEntries && paths.checkout && (
        <div className={styles.dock}>
          <Link className={styles.primary} href={paths.checkout}>
            <span>إتمام الشراء</span>
            <span className={styles.primaryPrice}>{formatPrice(cart.total)}</span>
          </Link>
        </div>
      )}
    </BoldShell>
  );
}
