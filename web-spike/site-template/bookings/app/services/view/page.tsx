'use client';

import { useEffect, useState } from 'react';
import { BoldServicePage } from '@/features/booking-flow/presentation/bold/BoldServicePage';
import type { BookingService } from '@/features/booking-catalog/domain/booking';
import { browserBooking } from '@/lib/catalog';
import { builtPalette } from '@/lib/site-palette';
import { useAddressId } from '@/lib/use-address-id';
import { paths } from '@/lib/paths';

const palette = builtPalette();

export default function ServiceRuntimePage() {
  const id = useAddressId();
  const [service, setService] = useState<BookingService | null>(null);
  const [missing, setMissing] = useState(false);

  useEffect(() => {
    if (id === null) return;
    if (!id) {
      setMissing(true);
      return;
    }
    let active = true;
    browserBooking()
      .service(id)
      .then((found) => {
        if (!active) return;
        if (found) setService(found);
        else setMissing(true);
      })
      .catch(() => {
        if (active) setMissing(true);
      });
    return () => {
      active = false;
    };
  }, [id]);

  if (missing) {
    return (
      <main style={{ padding: '96px 24px' }}>
        <h1 style={{ fontSize: 28 }}>الخدمة مش موجودة</h1>
        <p style={{ marginTop: 12 }}>
          <a href={paths.home}>رجوع للحجز</a>
        </p>
      </main>
    );
  }
  if (!service) {
    return (
      <main style={{ padding: '96px 24px' }}>
        <p>جارٍ تحميل الخدمة…</p>
      </main>
    );
  }
  return <BoldServicePage service={service} palette={palette} />;
}
