'use client';

import { useRouter } from 'next/navigation';
import { useEffect, useState, type CSSProperties } from 'react';
import { boldCssVariables } from '@/design/bold/tokens';
import type { BoldPalette } from '@/design/bold/palettes';
import { paths } from '@/lib/paths';
import { useRuntimePalette } from '@/features/store-catalog/presentation/useRuntimePalette';
import styles from '@/design/bold/site.module.css';
import { signedOut } from '../../domain/session';
import { authRepository, setSession } from '../useSession';

/** Signing out is a page, not a hidden click: it does the work and says so. */
export function BoldSignOutPage({ palette }: { palette: BoldPalette }) {
  const shown = useRuntimePalette(palette);
  const router = useRouter();
  const [done, setDone] = useState(false);

  useEffect(() => {
    let active = true;
    authRepository
      .signOut()
      .catch(() => undefined)
      .then(() => {
        setSession(signedOut);
        if (!active) return;
        setDone(true);
        router.push(paths.home);
      });
    return () => {
      active = false;
    };
  }, [router]);

  return (
    <div className={styles.page} style={boldCssVariables(shown) as CSSProperties}>
      <section className={styles.stage}>
        <div className={styles.column}>
          <aside className={styles.aside}>
            <p className={styles.label}>الحساب</p>
            <h1 className={styles.masthead}>خروج</h1>
            <p className={styles.blockSub}>{done ? 'تم الخروج.' : 'بنسجّل خروجك…'}</p>
          </aside>
        </div>
      </section>
    </div>
  );
}
