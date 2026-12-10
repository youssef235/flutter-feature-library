'use client';

import Link from 'next/link';
import type { BoldPalette } from '@/design/bold/palettes';
import { BoldChrome } from '@/components/bold/BoldChrome';
import { arabicDigits, formatPrice, formatRating } from '@/lib/format';
import { paths } from '@/lib/paths';
import type { BookingSpecialist } from '../../domain/booking';
import styles from '@/design/bold/site.module.css';

type Props = { specialist: BookingSpecialist; palette: BoldPalette };

/**
 * One specialist: who they are, what they do, what people said.
 *
 * A service row links to its own page only when the server sent that service's
 * id. Without an id there is nothing to ask availability by, so the row stays
 * a fact instead of a link that fails on the tap.
 */
export function BoldSpecialistPage({ specialist, palette }: Props) {
  return (
    <BoldChrome
      storeName={specialist.name}
      palette={palette}
      marquee={[specialist.name, specialist.title, specialist.venueName]}
      cartCount={0}
    >
      <section className={styles.stage}>
        <div className={styles.column}>
          <aside className={styles.aside}>
            <p className={styles.label}>{specialist.title || 'متخصص'}</p>
            <h1 className={`${styles.masthead} ${styles.mastheadHome}`}>{specialist.name}</h1>
            <p className={styles.blockSub}>{specialist.venueName}</p>
            <div className={styles.facts}>
              <div className={styles.fact}>
                <span>التقييم</span>
                <span className={styles.factValue}>{formatRating(specialist.rating)}</span>
              </div>
              <div className={styles.fact}>
                <span>خبرة</span>
                <span className={styles.factValue}>
                  {arabicDigits(String(specialist.yearsExperience))} سنة
                </span>
              </div>
              <div className={styles.fact}>
                <span>حجوزات</span>
                <span className={styles.factValue}>{specialist.bookingsLabel || '—'}</span>
              </div>
              <div className={styles.fact}>
                <span>الالتزام بالمواعيد</span>
                <span className={styles.factValue}>{arabicDigits(String(specialist.commitmentPct))}٪</span>
              </div>
            </div>
            {paths.home && (
              <Link className={styles.backLink} href={paths.home}>
                رجوع للحجز
              </Link>
            )}
          </aside>
        </div>

        <div className={styles.flow}>
          <section className={styles.section}>
            <div className={styles.head}>
              <p className={styles.label}>خدماته</p>
              <span className={styles.headCount}>
                {arabicDigits(String(specialist.services.length))} خدمة
              </span>
            </div>
            {specialist.services.length === 0 && <p className={styles.note}>لسه مفيش خدمات منشورة.</p>}
            {specialist.services.map((service) =>
              service.id && paths.service ? (
                <Link className={styles.catRow} key={`${service.id}-${service.name}`} href={paths.service(service.id)}>
                  <span className={styles.catName}>{service.name}</span>
                  <span className={styles.catMeta}>
                    {arabicDigits(String(service.durationMin))} دقيقة · {formatPrice(service.priceEgp)}
                  </span>
                </Link>
              ) : (
                <div className={styles.catRow} key={`${service.name}-${service.durationMin}`}>
                  <span className={styles.catName}>{service.name}</span>
                  <span className={styles.catMeta}>
                    {arabicDigits(String(service.durationMin))} دقيقة · {formatPrice(service.priceEgp)}
                  </span>
                </div>
              ),
            )}
          </section>

          {specialist.reviews.length > 0 && (
            <section className={styles.section}>
              <div className={styles.head}>
                <p className={styles.label}>آراء العملاء</p>
                <span className={styles.headCount}>
                  {arabicDigits(String(specialist.reviews.length))} رأي
                </span>
              </div>
              {specialist.reviews.map((review) => (
                <div className={styles.catRow} key={`${review.authorName}-${review.stars}`}>
                  <span className={styles.catName}>{review.authorName}</span>
                  <span className={styles.catMeta}>{review.body}</span>
                </div>
              ))}
            </section>
          )}
        </div>
      </section>
    </BoldChrome>
  );
}
