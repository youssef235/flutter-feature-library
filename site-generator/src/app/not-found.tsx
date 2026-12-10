import Link from 'next/link';
import styles from '@/features/store-catalog/presentation/StoreIndex.module.css';

/**
 * A missing page, in the store's own language: the same hairline, the same
 * type, and one way back. Generated sites get this page too, so a visitor who
 * lands on a dead product link still knows where they are.
 */
export default function NotFound() {
  return (
    <div className={styles.page}>
      <header className={styles.header}>
        <p className={styles.kicker}>المتجر</p>
        <h1 className={styles.name}>الصفحة غير موجودة</h1>
      </header>

      <main className={styles.main}>
        <section className={styles.section}>
          <p className={styles.subtitle}>
            الرابط اللي فتحته مش موجود، أو المنتج اتشال من المتجر.
          </p>
          <p style={{ marginTop: 16, fontSize: 'var(--fs-body)', lineHeight: 1.9, color: 'var(--color-label)' }}>
            <Link href="/" style={{ color: 'var(--color-action)' }}>
              رجوع لكل المنتجات
            </Link>
          </p>
        </section>
      </main>
    </div>
  );
}
