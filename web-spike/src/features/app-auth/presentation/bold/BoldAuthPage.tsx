'use client';

import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { useState, type CSSProperties } from 'react';
import { boldCssVariables } from '@/design/bold/tokens';
import type { BoldPalette } from '@/design/bold/palettes';
import { paths } from '@/lib/paths';
import { useRuntimePalette } from '@/features/store-catalog/presentation/useRuntimePalette';
import styles from '@/design/bold/site.module.css';
import { authRepository, setSession } from '../useSession';

type Props = { palette: BoldPalette; mode: 'sign-in' | 'sign-up' };

/** Sign in and sign up: one form, one column, the same grammar as the store. */
export function BoldAuthPage({ palette, mode }: Props) {
  const shown = useRuntimePalette(palette);
  const router = useRouter();
  const [displayName, setDisplayName] = useState('');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const signingUp = mode === 'sign-up';
  const title = signingUp ? 'حساب جديد' : 'تسجيل الدخول';

  async function submit(event: React.FormEvent) {
    event.preventDefault();
    setBusy(true);
    setError(null);
    try {
      const session = signingUp
        ? await authRepository.signUp({ displayName, email, password })
        : await authRepository.signIn({ email, password });
      setSession(session);
      router.push(paths.account ?? paths.home);
    } catch (failure) {
      setError((failure as Error).message || 'مش قادر أكمّل، جرّب تاني.');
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
            <h1 className={styles.masthead}>{title}</h1>
            <p className={styles.blockSub}>
              {signingUp ? 'اسمك وبريدك وكلمة سر من ٦ حروف على الأقل.' : 'بريدك وكلمة السر اللي سجّلت بيها.'}
            </p>
          </aside>
        </div>

        <div className={styles.flow}>
            <form className={styles.fields} onSubmit={submit}>
              {signingUp && (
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
                    autoComplete="name"
                  />
                </div>
              )}
              <div className={styles.field}>
                <label className={styles.fieldLabel} htmlFor="email">
                  البريد
                </label>
                <input
                  id="email"
                  className={styles.input}
                  type="email"
                  value={email}
                  onChange={(event) => setEmail(event.target.value)}
                  required
                  autoComplete="email"
                  dir="ltr"
                />
              </div>
              <div className={styles.field}>
                <label className={styles.fieldLabel} htmlFor="password">
                  كلمة السر
                </label>
                <input
                  id="password"
                  className={styles.input}
                  type="password"
                  value={password}
                  onChange={(event) => setPassword(event.target.value)}
                  required
                  minLength={signingUp ? 6 : undefined}
                  autoComplete={signingUp ? 'new-password' : 'current-password'}
                  dir="ltr"
                />
              </div>

              {error && <p className={styles.error}>{error}</p>}

              <button className={styles.primary} type="submit" disabled={busy}>
                <span>{busy ? '…' : title}</span>
              </button>

              <p className={styles.note}>
                {signingUp ? 'عندك حساب بالفعل؟ ' : 'أول مرة هنا؟ '}
                <Link href={(signingUp ? paths.signIn : paths.signUp) ?? paths.home}>
                  {signingUp ? 'سجّل دخول' : 'افتح حساب'}
                </Link>
              </p>
            </form>
        </div>
      </section>
    </div>
  );
}
