import Link from 'next/link';
import { paths } from '@/lib/paths';
import styles from '@/features/store-catalog/presentation/StoreIndex.module.css';

/** A dead link on a generated site still lands somewhere that names the store. */
export default function NotFound() {
  return (
    <div className={styles.page}>
      <header className={styles.header}>
        <p className={styles.kicker}>المتجر</p>
        <h1 className={styles.name}>الصفحة غير موجودة</h1>
      </header>

      <main className={styles.main}>
        <section className={styles.section}>
          <p className={styles.subtitle}>الرابط اللي فتحته مش موجود، أو المنتج اتشال من المتجر.</p>
          <p style={{ marginTop: 16, fontSize: 'var(--fs-body)', lineHeight: 1.9, color: 'var(--color-label)' }}>
            <Link href={paths.home} style={{ color: 'var(--color-action)' }}>
              رجوع للمتجر
            </Link>
          </p>
        </section>
      </main>
    </div>
  );
}
