'use client';

import Link from 'next/link';
import { useState } from 'react';
import type { BoldPalette } from '@/design/bold/palettes';
import { BoldChrome } from '@/components/bold/BoldChrome';
import { arabicDigits, formatPrice, formatRating } from '@/lib/format';
import { paths } from '@/lib/paths';
import type { BookingHome } from '../../domain/booking';
import styles from '@/design/bold/site.module.css';

type Props = { home: BookingHome; palette: BoldPalette };

/**
 * Where a booking starts: the specialty you came for, the places that offer it,
 * and the specialists people book most.
 *
 * A specialty narrows the places by what they say they do; it never sends a
 * visitor to a page this build does not have.
 */
export function BoldBookingHome({ home, palette }: Props) {
  const [specialty, setSpecialty] = useState<string | null>(null);
  const chosen = home.specialties.find((entry) => entry.id === specialty) ?? null;
  const venues = chosen
    ? home.nearbyVenues.filter((venue) => venue.tags.includes(chosen.name))
    : home.nearbyVenues;
  const empty = home.specialties.length === 0 && home.nearbyVenues.length === 0;

  return (
    <BoldChrome
      storeName={home.promo.title || 'الحجز'}
      palette={palette}
      marquee={['احجز', ...home.specialties.map((entry) => entry.name), 'مواعيد']}
      cartCount={0}
    >
      <section className={styles.stage}>
        <div className={styles.column}>
          <aside className={styles.aside}>
            <p className={styles.label}>الحجز</p>
            <h1 className={`${styles.masthead} ${styles.mastheadHome}`}>احجز معادك</h1>
            <p className={styles.blockSub}>
              {home.promo.subtitle || 'اختار المكان والخدمة، وشوف المواعيد المتاحة.'}
            </p>
            <div className={styles.facts}>
              <div className={styles.fact}>
                <span>أماكن</span>
                <span className={styles.factValue}>{arabicDigits(String(home.nearbyVenues.length))}</span>
              </div>
              <div className={styles.fact}>
                <span>تخصصات</span>
                <span className={styles.factValue}>{arabicDigits(String(home.specialties.length))}</span>
              </div>
            </div>
          </aside>
        </div>

        <div className={styles.flow}>
          {empty && (
            <div className={styles.emptyState}>
              <h2 className={styles.emptyTitle}>الحجز لسه مش متاح</h2>
              <p className={styles.emptyBody}>
                المكان ده موجود على المنصة، لكن خدماته ومواعيده لسه ما اتنشرتش. أول ما تتنشر
                هتلاقيها هنا بنفس الترتيب اللي في التطبيق.
              </p>
            </div>
          )}

          {home.specialties.length > 0 && (
            <section className={styles.section}>
              <div className={styles.head}>
                <p className={styles.label}>بتدور على إيه؟</p>
                <span className={styles.headCount}>{chosen ? chosen.name : 'الكل'}</span>
              </div>
              <div className={styles.chips}>
                <button
                  className={`${styles.chipLight} ${chosen === null ? styles.chipLightOn : ''}`}
                  type="button"
                  onClick={() => setSpecialty(null)}
                >
                  الكل
                </button>
                {home.specialties.map((entry) => (
                  <button
                    className={`${styles.chipLight} ${specialty === entry.id ? styles.chipLightOn : ''}`}
                    type="button"
                    key={entry.id}
                    onClick={() => setSpecialty(entry.id)}
                  >
                    {entry.name}
                  </button>
                ))}
              </div>
            </section>
          )}

          <section className={styles.section}>
            <div className={styles.head}>
              <p className={styles.label}>قريب منك</p>
              <span className={styles.headCount}>{arabicDigits(String(venues.length))} مكان</span>
            </div>
            {venues.length === 0 && <p className={styles.note}>مفيش أماكن في التخصص ده دلوقتي.</p>}
            {venues.map((venue) => (
              <Link
                className={styles.catRow}
                key={venue.id}
                href={paths.venue ? paths.venue(venue.id) : paths.home}
              >
                <span className={styles.catName}>{venue.name}</span>
                <span className={styles.catMeta}>
                  {venue.tags} · من {formatPrice(venue.priceFrom)}
                  {venue.nextSlotLabel ? ` · ${venue.nextSlotLabel}` : ''}
                </span>
              </Link>
            ))}
          </section>

          {home.featuredSpecialists.length > 0 && (
            <section className={styles.section}>
              <div className={styles.head}>
                <p className={styles.label}>الأكثر طلبًا</p>
                <span className={styles.headCount}>
                  {arabicDigits(String(home.featuredSpecialists.length))} متخصص
                </span>
              </div>
              <div className={styles.grid}>
                {home.featuredSpecialists.map((card) => (
                  <Link
                    className={styles.card}
                    key={card.id}
                    href={paths.specialist ? paths.specialist(card.id) : paths.home}
                  >
                    <div className={styles.cardBody}>
                      <p className={styles.cardName}>{card.name}</p>
                      <p className={styles.note}>
                        {[card.title, card.venueName].filter(Boolean).join(' · ')}
                      </p>
                      <p className={styles.cardPrice}>{formatRating(card.rating)}</p>
                    </div>
                  </Link>
                ))}
              </div>
            </section>
          )}
        </div>
      </section>
    </BoldChrome>
  );
}
