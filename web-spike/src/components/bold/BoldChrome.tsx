'use client';

import Link from 'next/link';
import type { CSSProperties, ReactNode } from 'react';
import { boldCssVariables } from '@/design/bold/tokens';
import type { BoldPalette } from '@/design/bold/palettes';
import { paths } from '@/lib/paths';
import styles from '@/design/bold/site.module.css';

type Props = {
  storeName: string;
  /** Colour only. Every page of the site shares this chrome. */
  palette: BoldPalette;
  /** Words for the marquee, in the order the page supplies them. */
  marquee: string[];
  /** The count the cart pill shows. Each template supplies its own cart. */
  cartCount: number;
  children: ReactNode;
};

/**
 * The site's chrome: the bar, the marquee and the footer, plus the palette's
 * custom properties. It knows the site's links and nothing about any feature's
 * data, so every template can use the same chrome over its own cart.
 */
export function BoldChrome({ storeName, palette, marquee, cartCount, children }: Props) {
  const words = marquee.length > 0 ? marquee : [storeName];

  return (
    <div className={styles.page} style={boldCssVariables(palette) as CSSProperties}>
      <header className={styles.bar}>
        <Link className={styles.wordmark} href={paths.home}>
          {storeName}
        </Link>
        <span className={styles.barLinks}>
          {paths.search && (
            <form className={styles.searchForm} action={paths.search} role="search">
              <input
                className={styles.searchInput}
                type="search"
                name="q"
                placeholder="دوّر في المتجر"
                aria-label="دوّر في المتجر"
              />
              <button className={styles.searchGo} type="submit">
                دوّر
              </button>
            </form>
          )}
          {paths.account && (
            <Link className={styles.cartPill} href={paths.account}>
              حسابي
            </Link>
          )}
          {paths.cart && (
            <Link className={styles.cartPill} href={paths.cart}>
              {cartCount > 0 ? `السلة ${arabicCount(cartCount)}` : 'السلة'}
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

/** Counts read as Arabic-Indic digits everywhere on the site. */
export function arabicCount(value: number): string {
  return String(value).replace(/[0-9]/g, (digit) => '٠١٢٣٤٥٦٧٨٩'[Number(digit)]);
}
