'use client';

import { useEffect, useState } from 'react';
import { BoldSpecialistPage } from '@/features/booking-catalog/presentation/bold/BoldSpecialistPage';
import type { BookingSpecialist } from '@/features/booking-catalog/domain/booking';
import { browserBooking } from '@/lib/catalog';
import { builtPalette } from '@/lib/site-palette';
import { useAddressId } from '@/lib/use-address-id';
import { paths } from '@/lib/paths';

const palette = builtPalette();

export default function SpecialistRuntimePage() {
  const id = useAddressId();
  const [specialist, setSpecialist] = useState<BookingSpecialist | null>(null);
  const [missing, setMissing] = useState(false);

  useEffect(() => {
    if (id === null) return;
    if (!id) {
      setMissing(true);
      return;
    }
    let active = true;
    browserBooking()
      .specialist(id)
      .then((found) => {
        if (!active) return;
        if (found) setSpecialist(found);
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
        <h1 style={{ fontSize: 28 }}>المتخصص مش موجود</h1>
        <p style={{ marginTop: 12 }}>
          <a href={paths.home}>رجوع للحجز</a>
        </p>
      </main>
    );
  }
  if (!specialist) {
    return (
      <main style={{ padding: '96px 24px' }}>
        <p>جارٍ تحميل الملف…</p>
      </main>
    );
  }
  return <BoldSpecialistPage specialist={specialist} palette={palette} />;
}
