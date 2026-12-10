'use client';

import Link from 'next/link';
import { useEffect, useState, type CSSProperties } from 'react';
import { boldCssVariables } from '@/design/bold/tokens';
import type { BoldPalette } from '@/design/bold/palettes';
import { browserApi } from '@/lib/catalog';
import { paths } from '@/lib/paths';
import { useRuntimePalette } from '@/features/store-catalog/presentation/useRuntimePalette';
import { useSession } from '@/features/app-auth/presentation/useSession';
import styles from '@/design/bold/site.module.css';
import { createSettingsRepository } from '../../data/settings-api';
import type { Settings } from '../../domain/settings';

const repository = createSettingsRepository(browserApi());
const modes: Array<{ id: string; label: string }> = [
  { id: 'system', label: 'حسب الجهاز' },
  { id: 'light', label: 'فاتح' },
  { id: 'dark', label: 'غامق' },
];

/** The visitor's preferences, as the app stores them. */
export function BoldSettingsPage({ palette }: { palette: BoldPalette }) {
  const shown = useRuntimePalette(palette);
  const { session, loading } = useSession();
  const [settings, setSettings] = useState<Settings | null>(null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [saved, setSaved] = useState(false);

  useEffect(() => {
    if (!session?.userId) return;
    let active = true;
    repository
      .get(session.userId)
      .then((fresh) => active && setSettings(fresh))
      .catch((failure) => active && setError((failure as Error).message));
    return () => {
      active = false;
    };
  }, [session?.userId]);

  async function put(changes: Partial<Settings>) {
    if (!session?.userId || !settings) return;
    const next = { ...settings, ...changes } as Settings;
    setSettings(next);
    setBusy(true);
    setError(null);
    setSaved(false);
    try {
      const fresh = await repository.update(session.userId, {
        themeMode: next.themeMode,
        language: next.language,
        notificationsEnabled: next.notificationsEnabled,
      });
      setSettings(fresh);
      setSaved(true);
    } catch (failure) {
      setError((failure as Error).message || 'مش قادر أحفظ.');
    } finally {
      setBusy(false);
    }
  }

  return (
    <div className={styles.page} style={boldCssVariables(shown) as CSSProperties}>
      <header className={styles.bar}>
        <Link className={styles.wordmark} href={paths.home}>
          المتجر
        </Link>
      </header>

      <section className={styles.stage}>
        <div className={styles.column}>
          <aside className={styles.aside}>
            <p className={styles.label}>الحساب</p>
            <h1 className={styles.masthead}>الإعدادات</h1>
            <p className={styles.blockSub}>الشكل واللغة والتنبيهات.</p>
            {paths.account && (
              <Link className={styles.backLink} href={paths.account}>
                بياناتي
              </Link>
            )}
          </aside>
        </div>

        <div className={styles.flow}>
            {loading && <p className={styles.note}>…</p>}
            {!loading && !session?.signedIn && (
              <p className={styles.note}>
                محتاج تسجّل دخول الأول. <Link href={paths.signIn ?? paths.home}>تسجيل الدخول</Link>
              </p>
            )}
            {session?.signedIn && settings && (
              <div className={styles.fields}>
                <div className={styles.field}>
                  <p className={styles.fieldLabel}>الشكل</p>
                  <div className={styles.chips}>
                    {modes.map((mode) => (
                      <button
                        key={mode.id}
                        type="button"
                        className={settings.themeMode === mode.id ? `${styles.chip} ${styles.chipOn}` : styles.chip}
                        onClick={() => put({ themeMode: mode.id })}
                        disabled={busy}
                      >
                        {mode.label}
                      </button>
                    ))}
                  </div>
                </div>
                <div className={styles.field}>
                  <p className={styles.fieldLabel}>اللغة</p>
                  <div className={styles.chips}>
                    {[
                      { id: 'ar', label: 'عربي' },
                      { id: 'en', label: 'English' },
                    ].map((language) => (
                      <button
                        key={language.id}
                        type="button"
                        className={settings.language === language.id ? `${styles.chip} ${styles.chipOn}` : styles.chip}
                        onClick={() => put({ language: language.id })}
                        disabled={busy}
                      >
                        {language.label}
                      </button>
                    ))}
                  </div>
                </div>
                <div className={styles.field}>
                  <p className={styles.fieldLabel}>التنبيهات</p>
                  <div className={styles.chips}>
                    <button
                      type="button"
                      className={settings.notificationsEnabled ? `${styles.chip} ${styles.chipOn}` : styles.chip}
                      onClick={() => put({ notificationsEnabled: !settings.notificationsEnabled })}
                      disabled={busy}
                    >
                      {settings.notificationsEnabled ? 'مفعّلة' : 'مقفولة'}
                    </button>
                  </div>
                </div>
                {error && <p className={styles.error}>{error}</p>}
                {saved && <p className={styles.note}>اتحفظ.</p>}
              </div>
            )}
        </div>
      </section>
    </div>
  );
}
