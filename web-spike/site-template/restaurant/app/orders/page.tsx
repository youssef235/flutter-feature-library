import type { Metadata } from 'next';
import { SignInGate } from '@/components/bold/SignInGate';
import { BoldOrdersPage } from '@/features/restaurant-orders/presentation/bold/BoldOrdersPage';
import { loadMenu } from '@/lib/restaurant-source';
import { loadSitePalette } from '@/lib/site-record';

export const metadata: Metadata = { title: 'طلباتي' };

/** Order history. It exists because the manifest selected `orders`. */
export default async function OrdersPage() {
  const menu = await loadMenu();
  const name = menu.restaurant.name || 'المطعم';
  const palette = await loadSitePalette();
  return (
    <SignInGate storeName={name} palette={palette} marquee={['طلباتي', name]}>
      <BoldOrdersPage restaurantName={name} orders={[]} palette={palette} />
    </SignInGate>
  );
}
