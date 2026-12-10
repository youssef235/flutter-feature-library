'use client';

import Link from 'next/link';
import { useState } from 'react';
import styles from '@/design/bold/site.module.css';

/** One line of any cart, whatever shop is behind it. */
export type CartLineView = {
  key: string;
  name: string;
  /** Size, extras, colour: whatever the line says about itself. */
  note: string;
  imageUrl: string | null;
  quantity: number;
  /** The quantity as this page writes numbers (Arabic-Indic on this site). */
  quantityLabel: string;
  lineTotal: string;
};

/** One row of the summary, with its money already formatted. */
export type CartTotalView = {
  label: string;
  value: string;
  tone?: 'accent' | 'total';
};

export type CartActionView = { href: string; label: string; priceLabel: string };

type Props = {
  kicker: string;
  title: string;
  countLabel: string;
  totalLabel: string;
  ready: boolean;
  busy: boolean;
  error: string | null;
  lines: CartLineView[];
  totals: CartTotalView[];
  coupon: { code: string; note: string } | null;
  /** The action that fills an empty cart: where it goes, and what it says. */
  emptyState: { title: string; body: string; href: string; label: string };
  action: CartActionView | null;
  /** Shown in place of the action when the shop has no checkout. */
  noActionNote: string | null;
  onQuantity: (key: string, quantity: number) => void;
  onRemove: (key: string) => void;
  onApplyCoupon: (code: string) => void;
  onRemoveCoupon: () => void;
  removeLabel: string;
  couponPlaceholder: string;
  couponApplyLabel: string;
  couponRemoveLabel: string;
  decrementLabel: string;
  incrementLabel: string;
};

/**
 * The cart, as a page.
 *
 * Every shop on the platform has the same cart: the lines the customer put
 * there, a coupon box, the totals, and one action to continue. What differs is
 * where the data comes from, so this takes the cart already in view shape and
 * calls back for the writes. Store and restaurant render this one component
 * over their own carts; there is no second cart to drift.
 */
export function BoldCartBody(props: Props) {
  const [code, setCode] = useState('');
  const hasLines = props.lines.length > 0;

  return (
    <section className={styles.stage}>
      <div className={styles.column}>
        <aside className={styles.aside}>
          <p className={styles.label}>{props.kicker}</p>
          <h1 className={styles.masthead}>{props.title}</h1>
          <p className={styles.blockSub}>
            {hasLines ? `${props.countLabel} · ${props.totalLabel}` : props.countLabel}
          </p>
          {hasLines && props.noActionNote && <p className={styles.blockSub}>{props.noActionNote}</p>}
          {hasLines && props.action && (
            <Link className={`${styles.primary} ${styles.blockCta}`} href={props.action.href}>
              <span>{props.action.label}</span>
              <span className={styles.primaryPrice}>{props.action.priceLabel}</span>
            </Link>
          )}
        </aside>

        {hasLines && (
          <div className={styles.sums}>
            {props.totals.map((row) => (
              <div
                className={`${styles.sumRow} ${row.tone === 'accent' ? styles.sumRowAccent : ''} ${
                  row.tone === 'total' ? styles.sumRowTotal : ''
                }`}
                key={row.label}
              >
                <span>{row.label}</span>
                <span>{row.value}</span>
              </div>
            ))}
          </div>
        )}
      </div>

      <div className={styles.flow}>
        {!props.ready && <p className={styles.empty}>…</p>}

        {props.ready && !hasLines && (
          <div className={styles.emptyState}>
            <h2 className={styles.emptyTitle}>{props.emptyState.title}</h2>
            <p className={styles.emptyBody}>{props.emptyState.body}</p>
            <div className={styles.emptyActions}>
              <Link className={styles.primary} href={props.emptyState.href}>
                <span>{props.emptyState.label}</span>
              </Link>
            </div>
          </div>
        )}

        {hasLines && (
          <>
            <div className={styles.head}>
              <p className={styles.label}>المنتجات</p>
              <span className={styles.headCount}>{props.countLabel}</span>
            </div>

            <div className={styles.entries}>
              {props.lines.map((line) => (
                <article className={styles.entry} key={line.key}>
                  {line.imageUrl ? (
                    // eslint-disable-next-line @next/next/no-img-element
                    <img className={styles.entryImage} src={line.imageUrl} alt="" />
                  ) : (
                    <div className={styles.entryImage} aria-hidden="true" />
                  )}
                  <div className={styles.entryBody}>
                    <p className={styles.entryName}>{line.name}</p>
                    <p className={styles.entryMeta}>{line.note || '—'}</p>
                    <div className={styles.qty}>
                      <button
                        className={styles.qtyBtn}
                        type="button"
                        onClick={() => props.onQuantity(line.key, line.quantity - 1)}
                        disabled={props.busy || line.quantity <= 1}
                        aria-label={props.decrementLabel}
                      >
                        −
                      </button>
                      <span className={styles.qtyValue}>{line.quantityLabel}</span>
                      <button
                        className={styles.qtyBtn}
                        type="button"
                        onClick={() => props.onQuantity(line.key, line.quantity + 1)}
                        disabled={props.busy}
                        aria-label={props.incrementLabel}
                      >
                        +
                      </button>
                    </div>
                  </div>
                  <div className={styles.entryEnd}>
                    <span className={styles.entryTotal}>{line.lineTotal}</span>
                    <button
                      className={styles.remove}
                      type="button"
                      onClick={() => props.onRemove(line.key)}
                      disabled={props.busy}
                    >
                      {props.removeLabel}
                    </button>
                  </div>
                </article>
              ))}
            </div>

            <form
              className={styles.coupon}
              onSubmit={(event) => {
                event.preventDefault();
                const trimmed = code.trim();
                if (!trimmed) return;
                props.onApplyCoupon(trimmed);
                setCode('');
              }}
            >
              <input
                className={styles.input}
                value={code}
                onChange={(event) => setCode(event.target.value)}
                placeholder={props.couponPlaceholder}
                aria-label={props.couponPlaceholder}
              />
              <button className={styles.pill} type="submit" disabled={props.busy || code.trim().length === 0}>
                {props.couponApplyLabel}
              </button>
            </form>

            {props.coupon && (
              <p className={styles.couponOn}>
                {props.coupon.note}
                <button className={styles.remove} type="button" onClick={props.onRemoveCoupon} disabled={props.busy}>
                  {props.couponRemoveLabel}
                </button>
              </p>
            )}
          </>
        )}

        {props.error && <p className={styles.error}>{props.error}</p>}
      </div>

      {hasLines && props.action && (
        <div className={styles.dock}>
          <Link className={styles.primary} href={props.action.href}>
            <span>{props.action.label}</span>
            <span className={styles.primaryPrice}>{props.action.priceLabel}</span>
          </Link>
        </div>
      )}
    </section>
  );
}
