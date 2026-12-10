'use client';

import { useState } from 'react';
import { arabicDigits } from '../domain/format';
import { HeartIcon } from './icons';
import styles from './ProductDetail.module.css';

type Props = {
  name: string;
  imageUrl: string | null;
  discountPercent: number | null;
  isNew: boolean;
};

/** The product photo, the one corner badge, and the favourite control. */
export function ProductMedia({ name, imageUrl, discountPercent, isNew }: Props) {
  const [favourite, setFavourite] = useState(false);
  const [broken, setBroken] = useState(false);

  return (
    <div className={styles.media}>
      {imageUrl && !broken ? (
        <img
          className={styles.mediaImage}
          src={imageUrl}
          alt={name}
          loading="eager"
          fetchPriority="high"
          onError={() => setBroken(true)}
        />
      ) : (
        <div className={styles.mediaEmpty} aria-hidden />
      )}

      <button
        type="button"
        className={styles.heart}
        aria-pressed={favourite}
        aria-label={favourite ? 'إزالة من المفضلة' : 'أضف للمفضلة'}
        onClick={() => setFavourite((value) => !value)}
        data-favourite={favourite || undefined}
      >
        <HeartIcon filled={favourite} />
      </button>

      {(isNew || discountPercent) && (
        <span className={styles.badge}>
          {isNew ? 'جديد' : <span dir="ltr">-{arabicDigits(String(discountPercent))}٪</span>}
        </span>
      )}
    </div>
  );
}
