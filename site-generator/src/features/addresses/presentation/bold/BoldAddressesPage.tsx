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
import { createAddressesRepository } from '../../data/addresses-api';
import type { SavedAddress } from '../../domain/address';

const repository = createAddressesRepository(browserApi());

/** Saved addresses: the list, one add form, and the two actions that matter. */
export function BoldAddressesPage({ palette }: { palette: BoldPalette }) {
  const shown = useRuntimePalette(palette);
  const { session, loading } = useSession();
  const [rows, setRows] = useState<SavedAddress[] | null>(null);
  const [label, setLabel] = useState('');
  const [details, setDetails] = useState('');
  const [phone, setPhone] = useState('');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const userId = session?.userId ?? null;

  useEffect(() => {
    if (!userId) return;
    let active = true;
    repository
      .list(userId)
      .then((fresh) => active && setRows(fresh))
      .catch((failure) => active && setError((failure as Error).message));
    return () => {
      active = false;
    };
  }, [userId]);

  async function add(event: React.FormEvent) {
    event.preventDefault();
    if (!userId) return;
    setBusy(true);
    setError(null);
    try {
      const fresh = await repository.add(userId, { label, details, phone, makeDefault: (rows ?? []).length === 0 });
      setRows([...(rows ?? []), fresh]);
      setLabel('');
      setDetails('');
      setPhone('');
    } catch (failure) {
      setError((failure as Error).message || 'مش قادر أضيف العنوان.');
    } finally {
      setBusy(false);
    }
  }

  async function remove(id: number) {
    if (!userId) return;
    setBusy(true);
    try {
      await repository.remove(userId, id);
      setRows((rows ?? []).filter((row) => row.id !== id));
    } catch (failure) {
      setError((failure as Error).message || 'مش قادر أمسح.');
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
            <h1 className={styles.masthead}>العناوين</h1>
            <p className={styles.blockSub}>
              {rows === null ? 'العنوان اللي بتختاره بيوصل عليه الطلب.' : rows.length === 0 ? 'مفيش عنوان محفوظ بعد.' : `${rows.length} عنوان محفوظ`}
            </p>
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
              <div className={styles.emptyState}>
                <h2 className={styles.emptyTitle}>عناوينك بتتحفظ هنا</h2>
                <p className={styles.emptyBody}>
                  سجّل دخولك مرة واحدة، وبعدها كل عنوان بتضيفه يفضل محفوظ ويظهرلك في الشحن بدل ما تكتبه كل مرة.
                </p>
                <div className={styles.emptyActions}>
                  <Link className={styles.primary} href={paths.signIn ?? paths.home}>
                    <span>تسجيل الدخول</span>
                  </Link>
                  {paths.signUp && (
                    <Link className={styles.backLink} href={paths.signUp}>
                      أو افتح حساب جديد
                    </Link>
                  )}
                </div>
              </div>
            )}
            {session?.signedIn && (
              <>
                <div className={styles.entries}>
                  {rows?.length === 0 && (
                    <div className={styles.emptyState}>
                      <h2 className={styles.emptyTitle}>لسه مفيش عنوان</h2>
                      <p className={styles.emptyBody}>
                        اكتب عنوان واحد تحت، وده اللي هنوصل عليه. تقدر تضيف أكتر من عنوان وتختار الافتراضي.
                      </p>
                    </div>
                  )}
                  {rows?.map((row) => (
                    <div className={styles.entry} key={row.id}>
                      <div className={styles.entryBody}>
                        <p className={styles.entryName}>
                          {row.label}
                          {row.isDefault ? ' · افتراضي' : ''}
                        </p>
                        <p className={styles.entryMeta}>{row.details}</p>
                        {row.phone && <p className={styles.entryMeta} dir="ltr">{row.phone}</p>}
                      </div>
                      <div className={styles.entryEnd}>
                        <button className={styles.remove} type="button" onClick={() => remove(row.id)} disabled={busy}>
                          مسح
                        </button>
                      </div>
                    </div>
                  ))}
                </div>

                <form className={styles.fields} onSubmit={add}>
                  <div className={styles.field}>
                    <label className={styles.fieldLabel} htmlFor="label">
                      اسم العنوان
                    </label>
                    <input
                      id="label"
                      className={styles.input}
                      value={label}
                      onChange={(event) => setLabel(event.target.value)}
                      placeholder="البيت، الشغل…"
                      required
                    />
                  </div>
                  <div className={styles.field}>
                    <label className={styles.fieldLabel} htmlFor="details">
                      العنوان
                    </label>
                    <input
                      id="details"
                      className={styles.input}
                      value={details}
                      onChange={(event) => setDetails(event.target.value)}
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
                  {error && <p className={styles.error}>{error}</p>}
                  <button className={styles.primary} type="submit" disabled={busy}>
                    <span>{busy ? '…' : 'أضف عنوان'}</span>
                  </button>
                </form>
              </>
            )}
        </div>
      </section>
    </div>
  );
}
