import type { Metadata } from 'next';
import { notFound } from 'next/navigation';
import { BoldProduct } from '@/features/store-catalog/presentation/bold/BoldProduct';
import { findProduct, loadCatalog, relatedProducts } from '@/lib/catalog-source';
import { loadSitePalette } from '@/lib/site-record';
import { paths } from '@/lib/paths';

type Params = { id: string };

export const dynamicParams = false;

export async function generateStaticParams(): Promise<Params[]> {
  const catalog = await loadCatalog();
  return catalog.products.map((product) => ({ id: product.id }));
}

export async function generateMetadata({ params }: { params: Promise<Params> }): Promise<Metadata> {
  const { id } = await params;
  const product = await findProduct(id);
  return { title: product ? product.name : 'منتج غير موجود' };
}

export default async function SiteProductPage({ params }: { params: Promise<Params> }) {
  const { id } = await params;
  const product = await findProduct(id);
  if (!product) notFound();
  const catalog = await loadCatalog();
  return (
    <BoldProduct
      product={product}
      related={await relatedProducts(product)}
      storeName={catalog.storeName || 'المتجر'}
      palette={await loadSitePalette()}
      links={{ cart: paths.cart ?? undefined, productPrefix: paths.productPrefix }}
      footerLeft={catalog.storeName || 'المتجر'}
    />
  );
}
