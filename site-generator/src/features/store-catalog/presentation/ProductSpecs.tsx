import type { ReactNode } from 'react';
import { arabicDigits, formatCount } from '../domain/format';
import type { Product } from '../domain/product';
import { ProductRow } from './ProductRow';
import { CashIcon, ClockIcon, FireIcon, PaletteIcon, ReturnIcon, RulerIcon, ShieldIcon, TagIcon } from './icons';
import styles from './ProductDetail.module.css';

type Row = { icon: ReactNode; text: string };

const SHIPPING: Row[] = [
  { icon: <ClockIcon />, text: 'توصيل من ٢ لـ ٤ أيام عمل لكل المحافظات' },
  { icon: <CashIcon />, text: 'الدفع عند الاستلام متاح' },
  { icon: <ReturnIcon />, text: 'إرجاع مجاني خلال ١٤ يوم' },
  { icon: <ShieldIcon />, text: 'ضمان سنة على عيوب الصناعة' },
];

function Section({ title, rows }: { title: string; rows: Row[] }) {
  return (
    <section className={styles.sideSection}>
      <h2 className={styles.sideTitle}>{title}</h2>
      <ul className={styles.sideList}>
        {rows.map((row) => (
          <li key={row.text} className={styles.sideRow}>
            <span className={styles.sideIcon}>{row.icon}</span>
            <span className={styles.sideText}>{row.text}</span>
          </li>
        ))}
      </ul>
    </section>
  );
}

/** The second column a wide screen gets: shipping, specs, and a few other products. */
export function ProductSpecs({ product, related }: { product: Product; related: Product[] }) {
  const specs: Row[] = [
    { icon: <TagIcon />, text: `العلامة: ${product.brand || '—'}` },
    ...(product.sizes.length
      ? [{ icon: <RulerIcon />, text: `المقاسات المتاحة: ${arabicDigits(String(product.sizes.length))}` }]
      : []),
    ...(product.colors.length
      ? [{ icon: <PaletteIcon />, text: `الألوان المتاحة: ${arabicDigits(String(product.colors.length))}` }]
      : []),
    ...(product.soldCount > 0
      ? [{ icon: <FireIcon />, text: `اتباع: ${formatCount(product.soldCount)} مرة` }]
      : []),
  ];

  return (
    <div>
      <Section title="الشحن والاسترجاع" rows={SHIPPING} />
      <Section title="المواصفات" rows={specs} />
      {related.length > 0 && (
        <section className={styles.sideSection}>
          <h2 className={styles.sideTitle}>منتجات مشابهة</h2>
          <div className={styles.relatedList}>
            {related.map((item) => (
              <ProductRow key={item.id} product={item} />
            ))}
          </div>
        </section>
      )}
    </div>
  );
}
