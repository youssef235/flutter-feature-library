import type { Metadata } from 'next';
import { SignInGate } from '@/components/bold/SignInGate';
import { BoldOrdersListPage } from '@/features/store-orders/presentation/bold/BoldOrdersListPage';
import { noOrders } from '@/features/store-orders/domain/order';
import { loadSitePalette } from '@/lib/site-record';
import { siteConfig } from '@/lib/config';

export const metadata: Metadata = { title: 'طلباتي' };

/** Order history. It exists because the manifest selected `store_orders`. */
export default async function OrdersPage() {
  const palette = await loadSitePalette();
  return (
    <SignInGate storeName={siteConfig.appId} palette={palette} marquee={['طلباتي']}>
      <BoldOrdersListPage storeName="طلباتي" baked={noOrders} palette={palette} />
    </SignInGate>
  );
}
