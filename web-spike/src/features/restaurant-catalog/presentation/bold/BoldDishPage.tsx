'use client';

import Link from 'next/link';
import { useState } from 'react';
import type { BoldPalette } from '@/design/bold/palettes';
import { BoldChrome } from '@/components/bold/BoldChrome';
import { arabicDigits, formatPrice, formatRating } from '@/lib/format';
import { paths } from '@/lib/paths';
import { browserRestaurantCart } from '@/lib/catalog';
import { useRestaurantCart } from '@/features/restaurant-cart/presentation/useRestaurantCart';
import { addedLines, pricedUnit } from '@/features/restaurant-cart/domain/restaurant-cart';
import type { MenuItem, MenuOption, Restaurant } from '../../domain/menu';
import styles from '@/design/bold/site.module.css';

type Props = { dish: MenuItem; restaurant: Restaurant; palette: BoldPalette };

/**
 * One dish: what it is, what it costs with the size and extras chosen, and the
 * button that puts it in the cart the app already keeps.
 */
export function BoldDishPage({ dish, restaurant, palette }: Props) {
  const { count, refresh } = useRestaurantCart();
  const [size, setSize] = useState<MenuOption | null>(dish.sizes[0] ?? null);
  const [extras, setExtras] = useState<MenuOption[]>([]);
  const [quantity, setQuantity] = useState(1);
  const [state, setState] = useState<'idle' | 'busy' | 'added' | 'signin'>('idle');
  const name = restaurant.name || 'المطعم';

  const toggleExtra = (extra: MenuOption) =>
    setExtras((chosen) =>
      chosen.some((entry) => entry.id === extra.id)
        ? chosen.filter((entry) => entry.id !== extra.id)
        : [...chosen, extra],
    );

  const add = async () => {
    setState('busy');
    try {
      const cart = await browserRestaurantCart().cart();
      await browserRestaurantCart().save(
        addedLines(cart.entries, dish, size, extras, quantity),
        cart.coupon?.code ?? '',
      );
      refresh();
      setState('added');
    } catch {
      setState('signin');
    }
  };

  return (
    <BoldChrome storeName={name} palette={palette} marquee={[name, dish.name]} cartCount={count}>
      <section className={styles.stage}>
        <div className={styles.column}>
          <aside className={styles.aside}>
            <p className={styles.label}>{restaurant.cuisines || 'المنيو'}</p>
            <h1 className={`${styles.masthead} ${styles.mastheadHome}`}>{dish.name}</h1>
            <p className={styles.blockSub}>{dish.description || 'صنف من منيو المطعم'}</p>
            <div className={styles.facts}>
              <div className={styles.fact}>
                <span>السعر</span>
                <span className={styles.factValue}>{formatPrice(pricedUnit(dish, size, extras))}</span>
              </div>
              {dish.rating !== null && (
                <div className={styles.fact}>
                  <span>التقييم</span>
                  <span className={styles.factValue}>{formatRating(dish.rating)}</span>
                </div>
              )}
              {dish.calories !== null && (
                <div className={styles.fact}>
                  <span>السعرات</span>
                  <span className={styles.factValue}>{arabicDigits(String(dish.calories))}</span>
                </div>
              )}
            </div>
            <Link className={styles.backLink} href={paths.home}>
              رجوع للمنيو
            </Link>
          </aside>
        </div>

        <div className={styles.flow}>
          {dish.imageUrl && (
            // eslint-disable-next-line @next/next/no-img-element
            <img className={styles.featuredImage} src={dish.imageUrl} alt="" />
          )}

          {dish.sizes.length > 0 && (
            <section className={styles.section}>
              <p className={styles.label}>الحجم</p>
              <div className={styles.chips}>
                {dish.sizes.map((option) => (
                  <button
                    className={`${styles.chipLight} ${size?.id === option.id ? styles.chipLightOn : ''}`}
                    type="button"
                    key={option.id}
                    onClick={() => setSize(option)}
                  >
                    {option.label}
                    {option.price > 0 ? ` + ${formatPrice(option.price)}` : ''}
                  </button>
                ))}
              </div>
            </section>
          )}

          {dish.extras.length > 0 && (
            <section className={styles.section}>
              <p className={styles.label}>إضافات</p>
              <div className={styles.chips}>
                {dish.extras.map((option) => (
                  <button
                    className={`${styles.chipLight} ${extras.some((entry) => entry.id === option.id) ? styles.chipLightOn : ''}`}
                    type="button"
                    key={option.id}
                    onClick={() => toggleExtra(option)}
                  >
                    {option.label}
                    {option.price > 0 ? ` + ${formatPrice(option.price)}` : ''}
                  </button>
                ))}
              </div>
            </section>
          )}

          <section className={styles.section}>
            <p className={styles.label}>الكمية</p>
            <div className={styles.qty}>
              <button
                className={styles.qtyBtn}
                type="button"
                onClick={() => setQuantity((value) => Math.max(1, value - 1))}
                disabled={quantity <= 1}
                aria-label="أقل"
              >
                −
              </button>
              <span className={styles.qtyValue}>{arabicDigits(String(quantity))}</span>
              <button
                className={styles.qtyBtn}
                type="button"
                onClick={() => setQuantity((value) => value + 1)}
                aria-label="أكتر"
              >
                +
              </button>
            </div>
          </section>

          <button
            className={styles.primary}
            type="button"
            onClick={() => void add()}
            disabled={state === 'busy'}
          >
            <span>أضف للسلة</span>
            <span className={styles.primaryPrice}>{formatPrice(pricedUnit(dish, size, extras) * quantity)}</span>
          </button>

          {state === 'added' && paths.cart && (
            <p className={styles.note}>
              اتضاف للسلة. <Link href={paths.cart}>افتح السلة</Link>
            </p>
          )}
          {state === 'signin' && (
            <p className={styles.note}>
              السلة بتحتاج تسجيل دخول. {paths.signIn && <Link href={paths.signIn}>سجّل دخولك</Link>}
            </p>
          )}
        </div>
      </section>
    </BoldChrome>
  );
}
