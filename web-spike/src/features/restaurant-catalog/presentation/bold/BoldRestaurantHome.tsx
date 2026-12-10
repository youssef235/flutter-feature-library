'use client';

import Link from 'next/link';
import type { BoldPalette } from '@/design/bold/palettes';
import { BoldChrome } from '@/components/bold/BoldChrome';
import { arabicDigits, formatPrice, formatRating } from '@/lib/format';
import { paths } from '@/lib/paths';
import { useRestaurantCart } from '@/features/restaurant-cart/presentation/useRestaurantCart';
import { itemsIn, type RestaurantMenu } from '../../domain/menu';
import { useMenu } from '../useMenu';
import styles from '@/design/bold/site.module.css';

type Props = { menu: RestaurantMenu; palette: BoldPalette };

/**
 * A restaurant's front page: who it is, what it charges, and the menu itself.
 *
 * The store's front page leads with categories; a restaurant's leads with the
 * restaurant's own facts and puts the food under them.
 */
export function BoldRestaurantHome({ menu: built, palette }: Props) {
  const menu = useMenu(built);
  const { count } = useRestaurantCart();
  const restaurant = menu.restaurant;
  const name = restaurant.name || 'المطعم';
  const hasMenu = menu.items.length > 0;

  return (
    <BoldChrome
      storeName={name}
      palette={palette}
      marquee={[name, ...menu.categories.map((category) => category.name)]}
      cartCount={count}
    >
      <section className={styles.stage}>
        <div className={styles.column}>
          <aside className={styles.aside}>
            <p className={styles.label}>المطعم</p>
            <h1 className={`${styles.masthead} ${styles.mastheadHome}`}>{name}</h1>
            <p className={styles.blockSub}>
              {[restaurant.cuisines, restaurant.deliveryTime].filter(Boolean).join(' · ') || 'منيو المطعم'}
            </p>

            <div className={styles.facts}>
              <div className={styles.fact}>
                <span>التقييم</span>
                <span className={styles.factValue}>
                  {formatRating(restaurant.rating)}
                  {restaurant.ratingCount > 0 ? ` · ${arabicDigits(String(restaurant.ratingCount))}` : ''}
                </span>
              </div>
              <div className={styles.fact}>
                <span>التوصيل</span>
                <span className={styles.factValue}>
                  {restaurant.deliveryFee === 0 ? 'مجاني' : formatPrice(restaurant.deliveryFee)}
                </span>
              </div>
              <div className={styles.fact}>
                <span>أصناف المنيو</span>
                <span className={styles.factValue}>{arabicDigits(String(menu.items.length))}</span>
              </div>
            </div>
          </aside>
        </div>

        <div className={styles.flow}>
          {!hasMenu && (
            <div className={styles.emptyState}>
              <h2 className={styles.emptyTitle}>المنيو لسه مش منشور</h2>
              <p className={styles.emptyBody}>
                المطعم ده موجود على المنصة، لكن الأصناف والأسعار لسه ما اتنشرتش. أول ما المنيو
                يتنشر هيظهر هنا بنفس الترتيب اللي في التطبيق.
              </p>
            </div>
          )}

          {hasMenu && (
            <>
              {menu.categories.map((category) => {
                const dishes = itemsIn(menu, category.id);
                if (dishes.length === 0) return null;
                return (
                  <section className={styles.section} key={category.id}>
                    <div className={styles.head}>
                      <p className={styles.label}>{category.name}</p>
                      <span className={styles.headCount}>{arabicDigits(String(dishes.length))} صنف</span>
                    </div>
                    <div className={styles.grid}>
                      {dishes.map((dish) => (
                        <Link
                          className={styles.card}
                          href={paths.menuItem ? paths.menuItem(dish.id) : paths.home}
                          key={dish.id}
                        >
                          {/* A menu without photography reads as a list, not as a
                              wall of empty frames: the dish's picture appears only
                              when the restaurant has one. */}
                          {dish.imageUrl && (
                            // eslint-disable-next-line @next/next/no-img-element
                            <img className={styles.cardImage} src={dish.imageUrl} alt="" />
                          )}
                          <div className={styles.cardBody}>
                            <p className={styles.cardName}>{dish.name}</p>
                            <p className={styles.cardPrice}>{formatPrice(dish.price)}</p>
                          </div>
                        </Link>
                      ))}
                    </div>
                  </section>
                );
              })}
            </>
          )}
        </div>
      </section>
    </BoldChrome>
  );
}
