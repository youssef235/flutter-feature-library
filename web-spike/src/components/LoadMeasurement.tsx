'use client';

import { useEffect, useState } from 'react';
import { arabicDigits } from '@/features/store-catalog/domain/format';

type Reading = { kilobytes: number; loadMs: number; firstPaintMs: number | null };

/**
 * Spike instrumentation: the numbers the visitor's own browser measured for
 * this page. Nothing is sent anywhere and nothing identifies anyone.
 */
export function LoadMeasurement() {
  const [reading, setReading] = useState<Reading | null>(null);

  useEffect(() => {
    const measure = () => {
      const nav = performance.getEntriesByType('navigation')[0] as PerformanceNavigationTiming | undefined;
      const resources = performance.getEntriesByType('resource') as PerformanceResourceTiming[];
      const transferred =
        (nav?.transferSize ?? 0) + resources.reduce((total, entry) => total + (entry.transferSize || 0), 0);
      const paint = performance.getEntriesByName('first-contentful-paint')[0];
      const end = nav?.loadEventEnd || performance.now();
      setReading({
        kilobytes: Math.round(transferred / 1024),
        loadMs: Math.round(end - (nav?.startTime ?? 0)),
        firstPaintMs: paint ? Math.round(paint.startTime) : null,
      });
    };

    if (document.readyState === 'complete') {
      measure();
      return;
    }
    window.addEventListener('load', measure, { once: true });
  }, []);

  if (!reading) return null;

  return (
    <p
      style={{
        margin: '24px 0 0',
        paddingTop: 12,
        borderTop: '1px solid var(--color-line)',
        color: 'var(--color-muted)',
        fontSize: 'var(--fs-label)',
        lineHeight: 1.6,
      }}
    >
      قياس من متصفحك: أول رسم {arabicDigits(String(reading.firstPaintMs ?? 0))} م.ث · تحميل كامل{' '}
      {arabicDigits((reading.loadMs / 1000).toFixed(1))} ث · {arabicDigits(String(reading.kilobytes))} ك.ب
    </p>
  );
}
