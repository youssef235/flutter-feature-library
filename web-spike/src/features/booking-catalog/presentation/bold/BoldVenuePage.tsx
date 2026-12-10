'use client';

import Link from 'next/link';
import type { BoldPalette } from '@/design/bold/palettes';
import { BoldChrome } from '@/components/bold/BoldChrome';
import { arabicDigits, formatPrice, formatRating } from '@/lib/format';
import { paths } from '@/lib/paths';
import type { BookingVenueDetail } from '../../domain/booking';
import styles from '@/design/bold/site.module.css';

type Props = { detail: BookingVenueDetail; palette: BoldPalette };

/** One place: what it does, the services you can book, who works there. */
export function BoldVenuePage({ detail, palette }: Props) {
  const { venue, services, specialists } = detail;
  return (
    <BoldChrome storeName={venue.name} palette={palette} marquee={[venue.name, venue.tags]} cartCount={0}>
      <section className={styles.stage}>
        <div className={styles.column}>
          <aside className={styles.aside}>
            <p className={styles.label}>{venue.tags || 'مكان'}</p>
            <h1 className={`${styles.masthead} ${styles.mastheadHome}`}>{venue.name}</h1>
            <p className={styles.blockSub}>
              {venue.nextSlotLabel || 'اختار خدمة وشوف المواعيد المتاحة.'}
            </p>
            <div className={styles.facts}>
              <div className={styles.fact}>
                <span>بيبدأ من</span>
                <span className={styles.factValue}>{formatPrice(venue.priceFrom)}</span>
              </div>
              <div className={styles.fact}>
                <span>المسافة</span>
                <span className={styles.factValue}>{arabicDigits(venue.distanceKm.toFixed(1))} كم</span>
              </div>
              <div className={styles.fact}>
                <span>خدمات</span>
                <span className={styles.factValue}>{arabicDigits(String(services.length))}</span>
              </div>
            </div>
            {paths.home && (
              <Link className={styles.backLink} href={paths.home}>
                رجوع لكل الأماكن
              </Link>
            )}
          </aside>
        </div>

        <div className={styles.flow}>
          <section className={styles.section}>
            <div className={styles.head}>
              <p className={styles.label}>الخدمات</p>
              <span className={styles.headCount}>{arabicDigits(String(services.length))} خدمة</span>
            </div>
            {services.length === 0 && <p className={styles.note}>المكان ده لسه مضافش خدماته.</p>}
            {services.map((service) => (
              <Link
                className={styles.catRow}
                key={service.id}
                href={paths.service ? paths.service(service.id) : paths.home}
              >
                <span className={styles.catName}>{service.title}</span>
                <span className={styles.catMeta}>
                  {arabicDigits(String(service.durationMin))} دقيقة · {formatPrice(service.priceFrom)}
                  {service.rating > 0 ? ` · ${formatRating(service.rating)}` : ''}
                </span>
              </Link>
            ))}
          </section>

          {specialists.length > 0 && (
            <section className={styles.section}>
              <div className={styles.head}>
                <p className={styles.label}>اللي بيشتغلوا هنا</p>
                <span className={styles.headCount}>
                  {arabicDigits(String(specialists.length))} متخصص
                </span>
              </div>
              {specialists.map((person) => (
                <Link
                  className={styles.catRow}
                  key={person.id}
                  href={paths.specialist ? paths.specialist(person.id) : paths.home}
                >
                  <span className={styles.catName}>{person.name}</span>
                  <span className={styles.catMeta}>
                    {person.title} · {arabicDigits(String(person.yearsExperience))} سنة خبرة
                  </span>
                </Link>
              ))}
            </section>
          )}
        </div>
      </section>
    </BoldChrome>
  );
}
