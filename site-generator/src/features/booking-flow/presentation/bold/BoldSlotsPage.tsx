'use client';

import Link from 'next/link';
import { useState } from 'react';
import type { BoldPalette } from '@/design/bold/palettes';
import { BoldChrome } from '@/components/bold/BoldChrome';
import { arabicDigits, formatPrice } from '@/lib/format';
import { paths } from '@/lib/paths';
import type { BookingService } from '@/features/booking-catalog/domain/booking';
import { openingDay, periodLabel, type Availability, type Day, type Slot } from '../../domain/availability';
import styles from '@/design/bold/site.module.css';

type Props = { service: BookingService; availability: Availability; palette: BoldPalette };

/**
 * The calendar for one service: pick a day, pick a time, read the booking back.
 *
 * The site stops at the review. Placing a booking writes to the person's account
 * and can take money, so the confirm step stays in the app, and the page says so
 * instead of showing a button that would fail.
 */
export function BoldSlotsPage({ service, availability, palette }: Props) {
  const [day, setDay] = useState<Day | null>(openingDay(availability));
  const [slot, setSlot] = useState<Slot | null>(null);
  const empty = availability.days.length === 0;

  return (
    <BoldChrome
      storeName={service.venueName || 'الحجز'}
      palette={palette}
      marquee={[service.title, 'المواعيد', availability.monthLabel]}
      cartCount={0}
    >
      <section className={styles.stage}>
        <div className={styles.column}>
          <aside className={styles.aside}>
            <p className={styles.label}>{service.venueName}</p>
            <h1 className={`${styles.masthead} ${styles.mastheadHome}`}>{service.title}</h1>
            <p className={styles.blockSub}>
              {availability.monthLabel ? `مواعيد ${availability.monthLabel}` : 'اختار المعاد اللي يناسبك.'}
            </p>
            <div className={styles.facts}>
              <div className={styles.fact}>
                <span>المدة</span>
                <span className={styles.factValue}>
                  {arabicDigits(String(service.durationMin))} دقيقة
                </span>
              </div>
              <div className={styles.fact}>
                <span>السعر</span>
                <span className={styles.factValue}>{formatPrice(service.priceFrom)}</span>
              </div>
            </div>
            {paths.service && (
              <Link className={styles.backLink} href={paths.service(service.id)}>
                رجوع للخدمة
              </Link>
            )}
          </aside>
        </div>

        <div className={styles.flow}>
          {empty && (
            <div className={styles.emptyState}>
              <h2 className={styles.emptyTitle}>مفيش مواعيد معروضة</h2>
              <p className={styles.emptyBody}>
                المكان لسه ما نشرش مواعيده للخدمة دي. جرّب تاني بعدين أو اختار خدمة تانية.
              </p>
              {paths.home && (
                <div className={styles.emptyActions}>
                  <Link className={styles.primary} href={paths.home}>
                    <span>كل الأماكن</span>
                  </Link>
                </div>
              )}
            </div>
          )}

          {!empty && (
            <>
              <section className={styles.section}>
                <div className={styles.head}>
                  <p className={styles.label}>الأيام</p>
                  <span className={styles.headCount}>{availability.monthLabel}</span>
                </div>
                <div className={styles.chips}>
                  {availability.days.map((entry) => (
                    <button
                      className={`${styles.chipLight} ${day?.dateId === entry.dateId ? styles.chipLightOn : ''}`}
                      type="button"
                      key={entry.dateId}
                      disabled={entry.closed}
                      onClick={() => {
                        setDay(entry);
                        setSlot(null);
                      }}
                    >
                      {entry.weekdayLabel} {entry.dayNum}
                      {entry.closed ? ' · مقفول' : ` · ${arabicDigits(String(entry.availableCount))}`}
                    </button>
                  ))}
                </div>
                {availability.closedNote && <p className={styles.note}>{availability.closedNote}</p>}
              </section>

              {day && (
                <section className={styles.section}>
                  <div className={styles.head}>
                    <p className={styles.label}>المواعيد</p>
                    <span className={styles.headCount}>
                      {day.closed ? 'مقفول' : `${arabicDigits(String(day.availableCount))} متاح`}
                    </span>
                  </div>
                  {day.slots.length === 0 && <p className={styles.note}>اليوم ده مقفول.</p>}
                  <div className={styles.chips}>
                    {day.slots.map((entry) => (
                      <button
                        className={`${styles.chipLight} ${slot?.timeLabel === entry.timeLabel ? styles.chipLightOn : ''}`}
                        type="button"
                        key={`${entry.timeLabel}-${entry.period}`}
                        disabled={!entry.available}
                        onClick={() => setSlot(entry)}
                      >
                        {entry.timeLabel} · {periodLabel(entry.period)}
                      </button>
                    ))}
                  </div>
                </section>
              )}

              {day && slot && (
                <section className={styles.section}>
                  <div className={styles.head}>
                    <p className={styles.label}>راجع حجزك</p>
                  </div>
                  <div className={styles.sheetRow}>
                    <span className={styles.sheetKey}>الخدمة</span>
                    <span className={styles.sheetVal}>{service.title}</span>
                  </div>
                  <div className={styles.sheetRow}>
                    <span className={styles.sheetKey}>المكان</span>
                    <span className={styles.sheetVal}>{service.venueName}</span>
                  </div>
                  {service.specialistName && (
                    <div className={styles.sheetRow}>
                      <span className={styles.sheetKey}>المتخصص</span>
                      <span className={styles.sheetVal}>{service.specialistName}</span>
                    </div>
                  )}
                  <div className={styles.sheetRow}>
                    <span className={styles.sheetKey}>المعاد</span>
                    <span className={styles.sheetVal}>
                      {day.weekdayLabel} {day.dayNum} · {slot.timeLabel}
                    </span>
                  </div>
                  <div className={styles.sheetRow}>
                    <span className={styles.sheetKey}>السعر</span>
                    <span className={styles.sheetVal}>{formatPrice(service.priceFrom)}</span>
                  </div>
                  <p className={styles.note}>
                    تأكيد الحجز بيتم من التطبيق. الموقع بيعرض المواعيد ويجهّز الحجز لحد المراجعة،
                    ومش بيسجّل حجز باسمك.
                  </p>
                  {paths.signIn && (
                    <Link className={styles.backLink} href={paths.signIn}>
                      سجّل دخول عشان تشوف حجوزاتك
                    </Link>
                  )}
                </section>
              )}
            </>
          )}
        </div>
      </section>
    </BoldChrome>
  );
}
