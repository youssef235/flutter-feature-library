'use client';

import { useState } from 'react';
import type { BoldPalette } from '@/design/bold/palettes';
import { arabicDigits, formatPrice } from '@/features/store-catalog/domain/format';
import { BoldShell } from '@/features/store-catalog/presentation/bold/BoldShell';
import { shippingMethods } from '../../domain/cart';
import { useCheckoutPage } from '../useCheckoutPage';
import styles from '@/design/bold/site.module.css';

type Props = { storeName: string; palette: BoldPalette };

/**
 * Checkout: the address, the city the delivery is priced for, the shipping
 * method, the payment label the server offers, and the order as it stands.
 *
 * The last step is a review, not a submit: placing the order is a commitment
 * the reader makes, so the page shows the exact request it would send and
 * stops there.
 */
export function BoldCheckoutPage({ storeName, palette }: Props) {
  const checkout = useCheckoutPage();
  const [reviewing, setReviewing] = useState(false);
  const { cart } = checkout;

  // A cart that has not arrived is not an empty cart: until it does, the page
  // says what it is doing, and if it never arrives it offers the retry instead
  // of a form priced at zero.
  if (checkout.state !== 'ready') {
    return (
      <BoldShell storeName={storeName} palette={palette} marquee={['إتمام الشراء', storeName]}>
        <section className={styles.stage}>
          <div className={styles.column}>
            <aside className={styles.aside}>
              <p className={styles.label}>الطلب</p>
              <h1 className={styles.masthead}>إتمام الشراء</h1>
              <p className={styles.blockSub}>
                {checkout.state === 'loading' ? 'بنجهّز السلة…' : 'السلة ما وصلتش.'}
              </p>
            </aside>
          </div>
          <div className={styles.flow}>
            {checkout.state === 'failed' ? (
              <div className={styles.emptyState}>
                <h2 className={styles.emptyTitle}>مش قادرين نجهّز الطلب دلوقتي</h2>
                <p className={styles.emptyBody}>السلة أخدت وقت أطول من اللازم. جرّب تاني.</p>
                <div className={styles.emptyActions}>
                  <button className={styles.primary} type="button" onClick={checkout.retry}>
                    <span>جرّب تاني</span>
                  </button>
                </div>
              </div>
            ) : (
              <p className={styles.empty}>…</p>
            )}
          </div>
        </section>
      </BoldShell>
    );
  }

  return (
    <BoldShell storeName={storeName} palette={palette} marquee={['إتمام الشراء', storeName]}>
      <section className={styles.stage}>
        <div className={styles.column}>
          <aside className={styles.aside}>
          <p className={styles.label}>الطلب</p>
          <h1 className={styles.masthead}>إتمام الشراء</h1>
          <p className={styles.blockSub}>
            {arabicDigits(String(cart.itemCount))} قطعة · {formatPrice(cart.total)}
          </p>
          <div className={styles.blockSums}>
            <div className={styles.sumRow}>
              <span>المجموع الفرعي</span>
              <span>{formatPrice(cart.subtotal)}</span>
            </div>
            {cart.seasonDiscount > 0 && (
              <div className={`${styles.sumRow} ${styles.sumRowAccent}`}>
                <span>خصم الموسم</span>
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
              <span>{cart.needsCity ? 'بعد اختيار المدينة' : cart.shippingCost === 0 ? 'مجاني' : formatPrice(cart.shippingCost)}</span>
            </div>
            <div className={`${styles.sumRow} ${styles.sumRowTotal}`}>
              <span>الإجمالي</span>
              <span>{formatPrice(cart.total)}</span>
            </div>
          </div>
          <button
            className={`${styles.primary} ${styles.blockCta}`}
            type="button"
            onClick={() => setReviewing(true)}
            disabled={!checkout.canReview}
          >
            <span>مراجعة الطلب</span>
            <span className={styles.primaryPrice}>{formatPrice(cart.total)}</span>
          </button>

          <div className={styles.steps}>
            <p className={styles.filterLabel}>الخطوات</p>
            {[
              { label: 'العنوان والمدينة', done: true },
              { label: 'طريقة الشحن', done: true },
              { label: 'طريقة الدفع', done: true },
              { label: 'المراجعة', done: reviewing },
            ].map((step, index) => (
              <span
                className={step.done ? `${styles.step} ${styles.stepOn}` : styles.step}
                key={step.label}
              >
                <span className={styles.stepNum}>{arabicDigits(String(index + 1))}</span>
                <span>{step.label}</span>
              </span>
            ))}
          </div>
          </aside>
        </div>

        <div className={styles.flow}>
          <div className={styles.fields}>
            <div className={styles.field}>
              <p className={styles.fieldLabel}>عنوان الشحن</p>
              {checkout.addresses.length > 0 && (
                <div className={styles.chips}>
                  {checkout.addresses.map((address) => {
                    const value = address.details || address.label;
                    const chosen = checkout.addressLabel === value;
                    return (
                      <button
                        key={address.id}
                        type="button"
                        className={chosen ? `${styles.pill} ${styles.pillOn}` : styles.pill}
                        onClick={() => checkout.selectAddress(address)}
                      >
                        {address.label}
                      </button>
                    );
                  })}
                </div>
              )}
              <input
                className={styles.input}
                value={checkout.addressLabel}
                onChange={(event) => checkout.setAddressLabel(event.target.value)}
                placeholder="الشارع والتفاصيل"
                aria-label="عنوان الشحن"
              />
            </div>

            <div className={styles.field}>
              <p className={styles.fieldLabel}>مدينة التوصيل</p>
              {checkout.cities.length > 0 ? (
                <div className={styles.chips}>
                  {checkout.cities.map((city) => (
                    <button
                      key={city.id}
                      type="button"
                      className={checkout.cityId === city.id ? `${styles.pill} ${styles.pillOn}` : styles.pill}
                      onClick={() => checkout.setCityId(city.id)}
                    >
                      {city.name} · {formatPrice(city.price)}
                    </button>
                  ))}
                </div>
              ) : (
                <p className={styles.note}>مفيش مدن توصيل مضافة في المتجر لسه.</p>
              )}
            </div>

            <div className={styles.field}>
              <p className={styles.fieldLabel}>الشحن</p>
              {shippingMethods.map((method) => {
                const chosen = checkout.shipping === method.id;
                return (
                  <button
                    key={method.id}
                    type="button"
                    className={chosen ? `${styles.choice} ${styles.choiceOn}` : styles.choice}
                    onClick={() => checkout.setShipping(method.id)}
                  >
                    <span className={chosen ? `${styles.square} ${styles.squareOn}` : styles.square}>
                      {chosen && <span className={styles.squareDot} />}
                    </span>
                    <span className={styles.choiceLabel}>{method.label}</span>
                    <span className={styles.headCount}>{method.eta}</span>
                  </button>
                );
              })}
            </div>

            <div className={styles.field}>
              <p className={styles.fieldLabel}>طريقة الدفع</p>
              {checkout.payments.map((label) => {
                const chosen = checkout.paymentLabel === label;
                return (
                  <button
                    key={label}
                    type="button"
                    className={chosen ? `${styles.choice} ${styles.choiceOn}` : styles.choice}
                    onClick={() => checkout.setPaymentLabel(label)}
                  >
                    <span className={chosen ? `${styles.square} ${styles.squareOn}` : styles.square}>
                      {chosen && <span className={styles.squareDot} />}
                    </span>
                    <span className={styles.choiceLabel}>{label}</span>
                  </button>
                );
              })}
            </div>

            <div className={styles.field}>
              <p className={styles.fieldLabel}>المنتجات ({arabicDigits(String(cart.entries.length))})</p>
              {cart.entries.map((entry) => (
                <div className={styles.sheetRow} key={entry.id}>
                  <span>
                    {entry.name}
                    {entry.quantity > 1
                      ? ` · ${arabicDigits(String(entry.quantity))} × ${formatPrice(entry.unitPrice)}`
                      : ''}
                  </span>
                  <span className={styles.sheetVal}>{formatPrice(entry.lineTotal)}</span>
                </div>
              ))}
            </div>

            {reviewing && (
              <div className={styles.sheet}>
                <div className={styles.head}>
                  <p className={styles.label}>الطلب زي ما هو</p>
                  <span className={styles.headCount}>{formatPrice(cart.total)}</span>
                </div>
                <div className={styles.sheetRow}>
                  <span className={styles.sheetKey}>العنوان</span>
                  <span className={styles.sheetVal}>{checkout.request.addressLabel}</span>
                </div>
                <div className={styles.sheetRow}>
                  <span className={styles.sheetKey}>المدينة</span>
                  <span className={styles.sheetVal}>
                    {cart.shippingCity?.name ?? (checkout.cityId ? checkout.cityId : '—')}
                  </span>
                </div>
                <div className={styles.sheetRow}>
                  <span className={styles.sheetKey}>الشحن</span>
                  <span className={styles.sheetVal}>
                    {shippingMethods.find((method) => method.id === checkout.request.shippingMethod)?.label ??
                      checkout.request.shippingMethod}{' '}
                    ({checkout.request.shippingMethod})
                  </span>
                </div>
                <div className={styles.sheetRow}>
                  <span className={styles.sheetKey}>الدفع</span>
                  <span className={styles.sheetVal}>{checkout.request.paymentLabel ?? '—'}</span>
                </div>
                <div className={styles.sheetRow}>
                  <span className={styles.sheetKey}>الإجمالي</span>
                  <span className={styles.sheetVal}>{formatPrice(cart.total)}</span>
                </div>
                <p className={styles.sheetNote}>
                  ده بالظبط اللي هيتبعت لـ POST /api/store-cart/me/checkout:
                </p>
                <pre className={styles.code}>{JSON.stringify(checkout.request, null, 2)}</pre>
                <p className={styles.sheetNote}>
                  الطلب مش بيتسجل من الموقع: إنشاء أوردر حقيقي على التطبيق محتاج موافقة صاحب المتجر،
                  فالخطوة اللي بعد المراجعة متوقفة لحد ما يوافق.
                </p>
              </div>
            )}
          </div>
        </div>
      </section>

      <div className={styles.dock}>
        <button
          className={styles.primary}
          type="button"
          onClick={() => setReviewing(true)}
          disabled={!checkout.canReview}
        >
          <span>{checkout.needsCity ? 'اختار مدينة التوصيل' : 'مراجعة الطلب'}</span>
          <span className={styles.primaryPrice}>{formatPrice(cart.total)}</span>
        </button>
      </div>
    </BoldShell>
  );
}
