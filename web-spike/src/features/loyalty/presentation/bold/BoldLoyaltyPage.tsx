'use client';

import { useEffect, useState } from 'react';
import type { BoldPalette } from '@/design/bold/palettes';
import { BoldChrome } from '@/components/bold/BoldChrome';
import { arabicDigits } from '@/lib/format';
import { browserLoyalty } from '@/lib/catalog';
import { emptyLoyalty, type Loyalty } from '../../domain/loyalty';
import styles from '@/design/bold/site.module.css';

type Props = { storeName: string; baked: Loyalty; palette: BoldPalette };

const TIMEOUT_MS = 8000;

/** Points, the tier they put you in, and what they can be spent on. */
export function BoldLoyaltyPage({ storeName, baked, palette }: Props) {
  const [loyalty, setLoyalty] = useState<Loyalty>(baked);
  const [state, setState] = useState<'loading' | 'ready' | 'failed'>('loading');

  useEffect(() => {
    let active = true;
    const timer = setTimeout(() => {
      if (active) setState('failed');
    }, TIMEOUT_MS);
    browserLoyalty()
      .overview()
      .then((fresh) => {
        if (!active) return;
        setLoyalty(fresh);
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
    <BoldChrome storeName={storeName} palette={palette} marquee={['نقاطي', storeName]} cartCount={0}>
      <section className={styles.stage}>
        <div className={styles.column}>
          <aside className={styles.aside}>
            <p className={styles.label}>{loyalty.tierLabel || 'الحساب'}</p>
            <h1 className={`${styles.masthead} ${styles.mastheadHome}`}>نقاطي</h1>
            <p className={styles.blockSub}>
              {loyalty.nextTierLabel
                ? `الفئة الجاية ${loyalty.nextTierLabel}${loyalty.nextTierPerks ? ` · ${loyalty.nextTierPerks}` : ''}`
                : 'كل طلب بيضيف نقاط تقدر تستخدمها في مكافآت.'}
            </p>
            <div className={styles.facts}>
              <div className={styles.fact}>
                <span>النقاط</span>
                <span className={styles.factValue}>{arabicDigits(String(loyalty.points))}</span>
              </div>
              <div className={styles.fact}>
                <span>إجمالي النقاط</span>
                <span className={styles.factValue}>{arabicDigits(String(loyalty.lifetimePoints))}</span>
              </div>
            </div>
          </aside>
        </div>

        <div className={styles.flow}>
          {state === 'loading' && <p className={styles.empty}>…</p>}

          {state === 'failed' && (
            <div className={styles.emptyState}>
              <h2 className={styles.emptyTitle}>مش قادرين نجيب نقاطك دلوقتي</h2>
              <p className={styles.emptyBody}>جرّب تحديث الصفحة بعد شوية.</p>
              <div className={styles.emptyActions}>
                <button className={styles.primary} type="button" onClick={() => window.location.reload()}>
                  <span>جرّب تاني</span>
                </button>
              </div>
            </div>
          )}

          {state === 'ready' && loyalty.rewards.length === 0 && loyalty.history.length === 0 && (
            <div className={styles.emptyState}>
              <h2 className={styles.emptyTitle}>لسه مفيش نقاط ولا مكافآت</h2>
              <p className={styles.emptyBody}>
                أول ما تعمل طلب، النقاط هتظهر هنا مع المكافآت اللي تقدر تصرفها بيها.
              </p>
            </div>
          )}

          {loyalty.rewards.length > 0 && (
            <section className={styles.section}>
              <div className={styles.head}>
                <p className={styles.label}>المكافآت</p>
                <span className={styles.headCount}>
                  {arabicDigits(String(loyalty.rewards.length))} مكافأة
                </span>
              </div>
              {loyalty.rewards.map((reward) => (
                <div className={styles.catRow} key={reward.id}>
                  <span className={styles.catName}>{reward.title}</span>
                  <span className={styles.catMeta}>
                    {arabicDigits(String(reward.cost))} نقطة
                    {reward.locked ? ` · ${reward.unlockLabel || 'مقفولة'}` : ''}
                    {reward.subtitle ? ` · ${reward.subtitle}` : ''}
                  </span>
                </div>
              ))}
            </section>
          )}

          {loyalty.history.length > 0 && (
            <section className={styles.section}>
              <div className={styles.head}>
                <p className={styles.label}>سجل النقاط</p>
              </div>
              {loyalty.history.map((entry) => (
                <div className={styles.sheetRow} key={`${entry.label}-${entry.at}`}>
                  <span className={styles.sheetKey}>{entry.label}</span>
                  <span className={styles.sheetVal}>
                    {entry.pointsDelta > 0 ? '+' : ''}
                    {arabicDigits(String(entry.pointsDelta))}
                  </span>
                </div>
              ))}
            </section>
          )}
        </div>
      </section>
    </BoldChrome>
  );
}
