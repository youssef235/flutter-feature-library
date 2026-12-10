'use client';

import { useEffect, useState } from 'react';
import type { BoldPalette } from '@/design/bold/palettes';
import { BoldChrome } from '@/components/bold/BoldChrome';
import { arabicDigits } from '@/lib/format';
import { browserSupport } from '@/lib/catalog';
import { noMessages, senderLabel, type SupportMessage } from '../../domain/support';
import styles from '@/design/bold/site.module.css';

type Props = { storeName: string; baked: SupportMessage[]; palette: BoldPalette };

const TIMEOUT_MS = 8000;

/**
 * The conversation with the shop, read only.
 *
 * Replying writes to the person's own thread, so it stays in the app - the same
 * rule the checkout, the booking confirmation and the rating follow.
 */
export function BoldSupportPage({ storeName, baked, palette }: Props) {
  const [messages, setMessages] = useState<SupportMessage[]>(baked);
  const [state, setState] = useState<'loading' | 'ready' | 'failed'>('loading');

  useEffect(() => {
    let active = true;
    const timer = setTimeout(() => {
      if (active) setState('failed');
    }, TIMEOUT_MS);
    browserSupport()
      .thread()
      .then((fresh) => {
        if (!active) return;
        setMessages(fresh);
        setState('ready');
      })
      .catch(() => {
        if (active) setState('failed');
      })
      .finally(() => clearTimeout(timer));
    return () => {
      active = false;
      clearTimeout(timer);
    };
  }, []);

  return (
    <BoldChrome storeName={storeName} palette={palette} marquee={['خدمة العملاء', storeName]} cartCount={0}>
      <section className={styles.stage}>
        <div className={styles.column}>
          <aside className={styles.aside}>
            <p className={styles.label}>الحساب</p>
            <h1 className={`${styles.masthead} ${styles.mastheadHome}`}>خدمة العملاء</h1>
            <p className={styles.blockSub}>
              {messages.length > 0
                ? `${arabicDigits(String(messages.length))} رسالة`
                : 'أي رسالة بينك وبين المتجر هتلاقيها هنا.'}
            </p>
          </aside>
        </div>

        <div className={styles.flow}>
          {state === 'loading' && <p className={styles.empty}>…</p>}

          {state === 'failed' && (
            <div className={styles.emptyState}>
              <h2 className={styles.emptyTitle}>مش قادرين نجيب المحادثة دلوقتي</h2>
              <p className={styles.emptyBody}>جرّب تحديث الصفحة بعد شوية.</p>
              <div className={styles.emptyActions}>
                <button className={styles.primary} type="button" onClick={() => window.location.reload()}>
                  <span>جرّب تاني</span>
                </button>
              </div>
            </div>
          )}

          {state === 'ready' && messages.length === 0 && (
            <div className={styles.emptyState}>
              <h2 className={styles.emptyTitle}>مفيش رسائل لسه</h2>
              <p className={styles.emptyBody}>
                لو محتاج تسأل عن طلب أو منتج، ابعت رسالتك من التطبيق وهتلاقي الرد هنا.
              </p>
            </div>
          )}

          {state === 'ready' &&
            messages.map((message, index) => (
              <section className={styles.section} key={`${message.at}-${index}`}>
                <div className={styles.head}>
                  <p className={styles.label}>{senderLabel(message.sender)}</p>
                </div>
                <p className={styles.note}>{message.body}</p>
              </section>
            ))}

          {state === 'ready' && messages.length > 0 && (
            <p className={styles.note}>الرد بيتم من التطبيق.</p>
          )}
        </div>
      </section>
    </BoldChrome>
  );
}
