import type { Metadata } from 'next';
import Link from 'next/link';
import { boldPalettes } from '@/design/bold/palettes';
import { loadCatalog } from '@/lib/catalog-source';

export const metadata: Metadata = { title: 'ثلاث لوحات لونية' };

/** One layout, three palettes. Same product in each, for comparison. */
export default async function PalettesPage() {
  const catalog = await loadCatalog();
  const product = catalog.products[0];

  return (
    <main
      style={{
        fontFamily: 'var(--font-plex-arabic), system-ui, sans-serif',
        padding: '36px 20px',
        maxWidth: '640px',
        margin: '0 auto',
        lineHeight: 1.8,
      }}
    >
      <h1 style={{ fontSize: '23px', margin: '0 0 6px' }}>لوحة واحدة، ثلاثة ألوان</h1>
      <p style={{ color: '#666', margin: '0 0 26px', fontSize: '14px' }}>
        نفس التصميم ونفس المقاسات. اللون فقط يتغيّر.
      </p>
      <ul style={{ listStyle: 'none', padding: 0, margin: 0, display: 'grid', gap: '12px' }}>
        {boldPalettes.map((palette) => (
          <li key={palette.id}>
            <Link
              href={`/palettes/${palette.id}/product/${product.id}/`}
              style={{
                display: 'flex',
                alignItems: 'center',
                gap: '14px',
                padding: '18px',
                border: '1px solid #ddd',
                color: 'inherit',
                textDecoration: 'none',
                background: palette.ground,
              }}
            >
              <span style={{ display: 'flex', gap: '4px' }}>
                {[palette.ground, palette.block, palette.action].map((colour) => (
                  <span
                    key={colour}
                    style={{
                      width: '22px',
                      height: '22px',
                      background: colour,
                      border: '1px solid rgba(0,0,0,0.12)',
                      borderRadius: '4px',
                    }}
                  />
                ))}
              </span>
              <strong style={{ fontSize: '15px', color: palette.onGround }}>{palette.label}</strong>
            </Link>
          </li>
        ))}
        <li>
          <Link
            href={`/palettes/site/product/${product.id}/`}
            style={{
              display: 'block',
              padding: '18px',
              border: '1px dashed #bbb',
              color: '#555',
              textDecoration: 'none',
              fontSize: '13px',
            }}
          >
            ألوان الموقع نفسه، مأخوذة من إعدادات التطبيق (primaryColor / cardColor / backgroundColor)
          </Link>
        </li>
      </ul>
    </main>
  );
}
