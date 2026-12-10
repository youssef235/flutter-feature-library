import { LoadMeasurement } from '@/components/LoadMeasurement';
import { StoreIndex } from '@/features/store-catalog/presentation/StoreIndex';
import { loadCatalog } from '@/lib/catalog-source';

export default async function StoreFrontPage() {
  const catalog = await loadCatalog();

  return (
    <StoreIndex
      storeName={catalog.storeName}
      sections={catalog.categories}
      footer={<LoadMeasurement />}
    />
  );
}
