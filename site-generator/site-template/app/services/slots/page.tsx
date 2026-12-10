'use client';

import { useEffect, useState } from 'react';
import { BoldSlotsPage } from '@/features/booking-flow/presentation/bold/BoldSlotsPage';
import type { BookingService } from '@/features/booking-catalog/domain/booking';
import type { Availability } from '@/features/booking-flow/domain/availability';
import { browserAvailability, browserBooking } from '@/lib/catalog';
import { builtPalette } from '@/lib/site-palette';
import { useAddressId } from '@/lib/use-address-id';
import { paths } from '@/lib/paths';

/** A calendar for a service this build never saw: `/services/<id>/slots/`. */
const palette = builtPalette();

export default function SlotsRuntimePage() {
  const id = useAddressId();
  const [found, setFound] = useState<{ service: BookingService; availability: Availability } | null>(null);
  const [missing, setMissing] = useState(false);

  useEffect(() => {
    if (id === null) return;
    if (!id) {
      setMissing(true);
      return;
    }
    let active = true;
    Promise.all([browserBooking().service(id), browserAvailability().availability(id)])
      .then(([service, availability]) => {
        if (!active) return;
        if (service) setFound({ service, availability });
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
  if (!found) {
    return (
      <main style={{ padding: '96px 24px' }}>
        <p>جارٍ تحميل المواعيد…</p>
      </main>
    );
  }
  return <BoldSlotsPage service={found.service} availability={found.availability} palette={palette} />;
}
