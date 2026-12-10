'use client';

import { useEffect, useState } from 'react';
import { BoldVenuePage } from '@/features/booking-catalog/presentation/bold/BoldVenuePage';
import type { BookingVenueDetail } from '@/features/booking-catalog/domain/booking';
import { browserBooking } from '@/lib/catalog';
import { builtPalette } from '@/lib/site-palette';
import { useAddressId } from '@/lib/use-address-id';
import { paths } from '@/lib/paths';

/** A place this build never saw: the worker sends every `/venues/<id>/` here. */
const palette = builtPalette();

export default function VenueRuntimePage() {
  const id = useAddressId();
  const [detail, setDetail] = useState<BookingVenueDetail | null>(null);
  const [missing, setMissing] = useState(false);

  useEffect(() => {
    if (id === null) return;
    if (!id) {
      setMissing(true);
      return;
    }
    let active = true;
    browserBooking()
      .venue(id)
      .then((found) => {
        if (!active) return;
        if (found) setDetail(found);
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
        <h1 style={{ fontSize: 28 }}>المكان مش موجود</h1>
        <p style={{ marginTop: 12 }}>
          <a href={paths.home}>رجوع للحجز</a>
        </p>
      </main>
    );
  }
  if (!detail) {
    return (
      <main style={{ padding: '96px 24px' }}>
        <p>جارٍ تحميل المكان…</p>
      </main>
    );
  }
  return <BoldVenuePage detail={detail} palette={palette} />;
}
