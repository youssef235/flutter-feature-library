import type { Metadata } from 'next';
import { notFound } from 'next/navigation';
import { BoldProduct } from '@/features/store-catalog/presentation/bold/BoldProduct';
import { boldPalettes, defaultBoldPalette, paletteById } from '@/design/bold/palettes';
import { withSiteTheme } from '@/design/bold/tokens';
import { loadAppConfig } from '@/lib/app-config';
import { findProduct, loadCatalog, relatedProducts } from '@/lib/catalog-source';

type Params = { palette: string; id: string };

export const dynamicParams = false;

/** Every palette the bold layout ships with, plus the site's own colours. */
const paletteIds = [...boldPalettes.map((palette) => palette.id), 'site'];

export async function generateStaticParams(): Promise<Params[]> {
  const catalog = await loadCatalog();
  return paletteIds.flatMap((palette) => catalog.products.map((product) => ({ palette, id: product.id })));
}

/**
 * `site` is not a shipped palette: it is the default bold palette with the
 * site's own brand colours applied from `/api/v1/app-config`, which is how a
 * customer's colours replace ours without touching a component.
 */
async function resolvePalette(id: string) {
  const shipped = paletteById(id);
  if (shipped) return shipped;
  if (id !== 'site') return null;
  const config = await loadAppConfig().catch(() => null);
  return withSiteTheme(defaultBoldPalette, config?.theme ?? null);
}

export async function generateMetadata({ params }: { params: Promise<Params> }): Promise<Metadata> {
  const { id, palette } = await params;
  const product = await findProduct(id);
  return { title: product ? `${product.name} — ${palette}` : 'منتج غير موجود' };
}

export default async function PaletteProductPage({ params }: { params: Promise<Params> }) {
  const { id, palette: paletteId } = await params;
  const product = await findProduct(id);
  if (!product) notFound();
  const palette = await resolvePalette(paletteId);
  if (!palette) notFound();
  return (
    <BoldProduct
      product={product}
      related={await relatedProducts(product)}
      storeName="المتجر"
      palette={palette}
    />
  );
}
