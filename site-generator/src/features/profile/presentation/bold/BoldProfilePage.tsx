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
import { createProfileRepository } from '../../data/profile-api';
import type { Profile } from '../../domain/profile';

const repository = createProfileRepository(browserApi());

/** The person's own details: read from the app, edited here, saved back. */
export function BoldProfilePage({ palette }: { palette: BoldPalette }) {
  const shown = useRuntimePalette(palette);
  const { session, loading } = useSession();
  const [profile, setProfile] = useState<Profile | null>(null);
  const [displayName, setDisplayName] = useState('');
  const [phone, setPhone] = useState('');
  const [bio, setBio] = useState('');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [saved, setSaved] = useState(false);

  useEffect(() => {
    if (!session?.userId) return;
    let active = true;
    repository
      .get(session.userId)
      .then((fresh) => {
        if (!active) return;
        setProfile(fresh);
        setDisplayName(fresh.displayName);
        setPhone(fresh.phone ?? '');
        setBio(fresh.bio ?? '');
      })
      .catch((failure) => active && setError((failure as Error).message));
    return () => {
      active = false;
    };
  }, [session?.userId]);

  async function save(event: React.FormEvent) {
    event.preventDefault();
    if (!session?.userId) return;
    setBusy(true);
    setError(null);
    setSaved(false);
    try {
      const fresh = await repository.update(session.userId, { displayName, phone, bio });
      setProfile(fresh);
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
        {paths.cart && (
          <Link className={styles.cartPill} href={paths.cart}>
            السلة
          </Link>
        )}
      </header>

      <section className={styles.stage}>
        <div className={styles.column}>
          <aside className={styles.aside}>
            <p className={styles.label}>الحساب</p>
            <h1 className={styles.masthead}>بياناتي</h1>
            <p className={styles.blockSub}>{profile?.email ?? session?.email ?? '—'}</p>
            {paths.settings && (
              <Link className={styles.backLink} href={paths.settings}>
                الإعدادات
              </Link>
            )}
            {paths.addresses && (
              <Link className={styles.backLink} href={paths.addresses}>
                العناوين
              </Link>
            )}
            {paths.signOut && (
              <Link className={styles.backLink} href={paths.signOut}>
                خروج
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
            {session?.signedIn && (
              <form className={styles.fields} onSubmit={save}>
                <div className={styles.field}>
                  <label className={styles.fieldLabel} htmlFor="displayName">
                    الاسم
                  </label>
                  <input
                    id="displayName"
                    className={styles.input}
                    value={displayName}
                    onChange={(event) => setDisplayName(event.target.value)}
                    required
                  />
                </div>
                <div className={styles.field}>
                  <label className={styles.fieldLabel} htmlFor="phone">
                    الموبايل
                  </label>
                  <input
                    id="phone"
                    className={styles.input}
                    value={phone}
                    onChange={(event) => setPhone(event.target.value)}
                    dir="ltr"
                  />
                </div>
                <div className={styles.field}>
                  <label className={styles.fieldLabel} htmlFor="bio">
                    نبذة
                  </label>
                  <input
                    id="bio"
                    className={styles.input}
                    value={bio}
                    onChange={(event) => setBio(event.target.value)}
                  />
                </div>
                {error && <p className={styles.error}>{error}</p>}
                {saved && <p className={styles.note}>اتحفظ.</p>}
                <button className={styles.primary} type="submit" disabled={busy}>
                  <span>{busy ? '…' : 'حفظ'}</span>
                </button>
              </form>
            )}
        </div>
      </section>
    </div>
  );
}
