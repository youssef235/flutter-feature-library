import type { Metadata } from 'next';
import Link from 'next/link';
import { loadCatalog } from '@/lib/catalog-source';

export const metadata: Metadata = { title: 'اتجاهان للتصميم' };

/** A way in to the two directions, side by side, on the same product. */
export default async function DesignsPage() {
  const catalog = await loadCatalog();
  const product = catalog.products[0];

  return (
    <main
      style={{
        fontFamily: 'var(--font-plex-arabic), system-ui, sans-serif',
        padding: '40px 22px',
        maxWidth: '620px',
        margin: '0 auto',
        lineHeight: 1.8,
      }}
    >
      <h1 style={{ fontSize: '24px', margin: '0 0 8px' }}>اتجاهان للتصميم</h1>
      <p style={{ color: '#666', margin: '0 0 28px', fontSize: '14px' }}>
        نفس المنتج، نفس البيانات، نفس البنية. كل اتجاه له رموز تصميم خاصة به.
      </p>
      <ul style={{ listStyle: 'none', padding: 0, margin: 0, display: 'grid', gap: '14px' }}>
        <li>
          <Link
            href={`/editorial/product/${product.id}/`}
            style={{ display: 'block', padding: '20px', border: '1px solid #ddd', color: 'inherit', textDecoration: 'none' }}
          >
            <strong style={{ display: 'block', fontSize: '17px' }}>الاتجاه الأول · تحريري</strong>
            <span style={{ fontSize: '13px', color: '#666' }}>ورق، خطوط رفيعة، مساحات واسعة</span>
          </Link>
        </li>
        <li>
          <Link
            href={`/bold/product/${product.id}/`}
            style={{ display: 'block', padding: '20px', border: '1px solid #ddd', background: '#10301F', color: '#F6F4EC', textDecoration: 'none' }}
          >
            <strong style={{ display: 'block', fontSize: '17px' }}>الاتجاه الثاني · جسور</strong>
            <span style={{ fontSize: '13px', color: '#D8FF3C' }}>كتل لونية، خط ضخم، حركة</span>
          </Link>
        </li>
        <li>
          <Link
            href={`/product/${product.id}/`}
            style={{ display: 'block', padding: '20px', border: '1px dashed #ccc', color: '#666', textDecoration: 'none', fontSize: '13px' }}
          >
            الصفحة الحالية (المرفوضة) للمقارنة
          </Link>
        </li>
      </ul>
    </main>
  );
}
