import type { Metadata } from 'next';
import { notFound } from 'next/navigation';
import { BoldProduct } from '@/features/store-catalog/presentation/bold/BoldProduct';
import { defaultBoldPalette } from '@/design/bold/palettes';
import { findProduct, loadCatalog, relatedProducts } from '@/lib/catalog-source';

type Params = { id: string };

export const dynamicParams = false;

export async function generateStaticParams(): Promise<Params[]> {
  const catalog = await loadCatalog();
  return catalog.products.map((product) => ({ id: product.id }));
}

export async function generateMetadata({ params }: { params: Promise<Params> }): Promise<Metadata> {
  const { id } = await params;
  const product = await findProduct(id);
  return { title: product ? `${product.name} — جسور` : 'منتج غير موجود' };
}

export default async function BoldProductPage({ params }: { params: Promise<Params> }) {
  const { id } = await params;
  const product = await findProduct(id);
  if (!product) notFound();
  return (
    <BoldProduct
      product={product}
      related={await relatedProducts(product)}
      storeName="المتجر"
      palette={defaultBoldPalette}
    />
  );
}
