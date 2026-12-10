import type { Metadata } from 'next';
import { notFound } from 'next/navigation';
import { LoadMeasurement } from '@/components/LoadMeasurement';
import { ProductDetail } from '@/features/store-catalog/presentation/ProductDetail';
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
  if (!product) return { title: 'منتج غير موجود' };
  return {
    title: product.name,
    description: product.description || product.name,
    openGraph: {
      title: product.name,
      description: product.description || product.name,
      images: product.imageUrl ? [product.imageUrl] : undefined,
    },
  };
}

export default async function ProductPage({ params }: { params: Promise<Params> }) {
  const { id } = await params;
  const product = await findProduct(id);
  if (!product) notFound();

  const related = await relatedProducts(product);

  return <ProductDetail product={product} related={related} footer={<LoadMeasurement />} />;
}
