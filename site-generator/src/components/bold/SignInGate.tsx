'use client';

import Link from 'next/link';
import { useEffect, useState, type ReactNode } from 'react';
import type { BoldPalette } from '@/design/bold/palettes';
import { paths } from '@/lib/paths';
import { BoldChrome } from './BoldChrome';
import styles from '@/design/bold/site.module.css';

type Session = { signedIn: boolean; anonymousSession: boolean };

type Props = {
  storeName: string;
  palette: BoldPalette;
  marquee: string[];
  children: ReactNode;
};

/**
 * A page whose data belongs to a signed-in person.
 *
 * A template app serves an anonymous session, so a visitor browses the shop
 * before signing in. A real app serves none: every read is 401 until someone
 * signs in. On those apps this stands in front of the page and says so, with
 * the one action that opens it, instead of showing an empty page. It brings the
 * site's own chrome with it: a page that closes still looks like this site.
 */
export function SignInGate({ storeName, palette, marquee, children }: Props) {
  const [state, setState] = useState<'checking' | 'open' | 'closed'>('checking');

  useEffect(() => {
    let active = true;
    fetch('/api/session', { cache: 'no-store' })
      .then((response) => response.json() as Promise<Session>)
      .then((session) => {
        if (!active) return;
        setState(session.signedIn || session.anonymousSession ? 'open' : 'closed');
      })
      .catch(() => {
        // The page's own data layer reports what failed; never hide a page
        // because the session check itself could not be read.
        if (active) setState('open');
      });
    return () => {
      active = false;
    };
  }, []);

  // While the check is in flight the page renders: a static export carries its
  // content in the HTML, and only a real app can close the page afterwards.
  if (state !== 'closed') return <>{children}</>;

  return (
    <BoldChrome storeName={storeName} palette={palette} marquee={marquee} cartCount={0}>
      <section className={styles.stage}>
        <div className={styles.authWrap}>
          <p className={styles.authKicker}>الحساب</p>
          <h1 className={styles.authTitle}>المتجر ده بيفتح بعد تسجيل الدخول</h1>
          <p className={styles.authSub}>
            السلة والطلبات والبيانات كلها على حسابك، فمحتاجين نعرف مين انت الأول.
            سجّل دخولك بحسابك أو افتح حساب جديد في دقيقة.
          </p>
          <div className={styles.emptyActions}>
            {paths.signIn && (
              <Link className={styles.primary} href={paths.signIn}>
                <span>تسجيل الدخول</span>
              </Link>
            )}
            {paths.signUp && (
              <Link className={styles.backLink} href={paths.signUp}>
                أو افتح حساب جديد
              </Link>
            )}
          </div>
        </div>
      </section>
    </BoldChrome>
  );
}
