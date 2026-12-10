'use client';

import Link from 'next/link';
import type { BoldPalette } from '@/design/bold/palettes';
import { BoldChrome } from '@/components/bold/BoldChrome';
import { arabicDigits, formatPrice, formatRating } from '@/lib/format';
import { paths } from '@/lib/paths';
import type { BookingService } from '@/features/booking-catalog/domain/booking';
import styles from '@/design/bold/site.module.css';

type Props = { service: BookingService; palette: BoldPalette };

/** One bookable service: what it costs, what is included, and the way to its calendar. */
export function BoldServicePage({ service, palette }: Props) {
  const slots = paths.serviceSlots ? paths.serviceSlots(service.id) : null;
  return (
    <BoldChrome
      storeName={service.venueName || 'الحجز'}
      palette={palette}
      marquee={[service.title, service.venueName]}
      cartCount={0}
    >
      <section className={styles.stage}>
        <div className={styles.column}>
          <aside className={styles.aside}>
            <p className={styles.label}>{service.venueName}</p>
            <h1 className={`${styles.masthead} ${styles.mastheadHome}`}>{service.title}</h1>
            <p className={styles.blockSub}>{service.description || 'خدمة من خدمات المكان.'}</p>
            <div className={styles.facts}>
              <div className={styles.fact}>
                <span>بيبدأ من</span>
                <span className={styles.factValue}>{formatPrice(service.priceFrom)}</span>
              </div>
              <div className={styles.fact}>
                <span>المدة</span>
                <span className={styles.factValue}>
                  {arabicDigits(String(service.durationMin))} دقيقة
                </span>
              </div>
              <div className={styles.fact}>
                <span>التقييم</span>
                <span className={styles.factValue}>
                  {formatRating(service.rating)}
                  {service.reviewCount > 0
                    ? ` · ${arabicDigits(String(service.reviewCount))}`
                    : ''}
                </span>
              </div>
              <div className={styles.fact}>
                <span>المكان</span>
                <span className={styles.factValue}>{service.area || '—'}</span>
              </div>
            </div>
            {slots && (
              <Link className={styles.primary} href={slots}>
                <span>اختار معاد</span>
                <span className={styles.primaryPrice}>{formatPrice(service.priceFrom)}</span>
              </Link>
            )}
            {paths.home && (
              <Link className={styles.backLink} href={paths.home}>
                رجوع
              </Link>
            )}
          </aside>
        </div>

        <div className={styles.flow}>
          {service.packages.length > 0 && (
            <section className={styles.section}>
              <div className={styles.head}>
                <p className={styles.label}>الباقات</p>
                <span className={styles.headCount}>
                  {arabicDigits(String(service.packages.length))} باقة
                </span>
              </div>
              {service.packages.map((entry) => (
                <div className={styles.catRow} key={`${entry.name}-${entry.priceEgp}`}>
                  <span className={styles.catName}>{entry.name}</span>
                  <span className={styles.catMeta}>
                    {entry.description} · {arabicDigits(String(entry.durationMin))} دقيقة ·{' '}
                    {formatPrice(entry.priceEgp)}
                  </span>
                </div>
              ))}
            </section>
          )}

          {service.specialistName && (
            <section className={styles.section}>
              <div className={styles.head}>
                <p className={styles.label}>المتخصص</p>
              </div>
              {paths.specialist && service.specialistId ? (
                <Link className={styles.catRow} href={paths.specialist(service.specialistId)}>
                  <span className={styles.catName}>{service.specialistName}</span>
                  <span className={styles.catMeta}>شوف ملفه</span>
                </Link>
              ) : (
                <p className={styles.note}>{service.specialistName}</p>
              )}
            </section>
          )}
        </div>
      </section>
    </BoldChrome>
  );
}
