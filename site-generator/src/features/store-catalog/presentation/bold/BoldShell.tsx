'use client';

import Link from 'next/link';
import type { CSSProperties, ReactNode } from 'react';
import { boldCssVariables } from '@/design/bold/tokens';
import type { BoldPalette } from '@/design/bold/palettes';
import { arabicDigits } from '@/features/store-catalog/domain/format';
import { useCart } from '@/features/store-cart/presentation/useCart';
import { useRuntimePalette } from '../useRuntimePalette';
import { paths } from '@/lib/paths';
import styles from '@/design/bold/site.module.css';

type Props = {
  storeName: string;
  /** Colour only. Every page of the site shares this chrome. */
  palette: BoldPalette;
  /** Words for the marquee, in the order the page supplies them. */
  marquee: string[];
  children: ReactNode;
};

/**
 * The site's chrome: the bar, the marquee and the footer, plus the palette's
 * custom properties. Pages supply their own stage; nothing here names a colour.
 */
export function BoldShell({ storeName, palette, marquee, children }: Props) {
  const { count } = useCart();
  const shownPalette = useRuntimePalette(palette);
  const words = marquee.length > 0 ? marquee : [storeName];

  return (
    <div className={styles.page} style={boldCssVariables(shownPalette) as CSSProperties}>
      <header className={styles.bar}>
        <Link className={styles.wordmark} href={paths.home}>
          {storeName}
        </Link>
        <span className={styles.barLinks}>
          {paths.account && (
            <Link className={styles.cartPill} href={paths.account}>
              حسابي
            </Link>
          )}
          {paths.cart && (
            <Link className={styles.cartPill} href={paths.cart}>
              {count > 0 ? `السلة ${arabicDigits(String(count))}` : 'السلة'}
            </Link>
          )}
        </span>
      </header>

      <div className={styles.marquee} aria-hidden="true">
        <div className={styles.track}>
          {[0, 1].map((copy) => (
            <span className={styles.trackSet} key={copy}>
              {words.map((word, index) => (
                <span className={styles.trackItem} key={`${copy}-${index}`}>
                  {word}
                  <span className={styles.asterisk}>✳</span>
                </span>
              ))}
            </span>
          ))}
        </div>
      </div>

      {children}

      <footer className={styles.foot}>
        <span>{storeName}</span>
        {paths.designs && (
          <Link className={styles.footLink} href={paths.designs}>
            الشاشات
          </Link>
        )}
      </footer>
    </div>
  );
}
