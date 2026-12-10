import type { Metadata } from 'next';
import { SignInGate } from '@/components/bold/SignInGate';
import { BoldRestaurantCartPage } from '@/features/restaurant-cart/presentation/bold/BoldRestaurantCartPage';
import { loadMenu } from '@/lib/restaurant-source';
import { loadSitePalette } from '@/lib/site-record';

export const metadata: Metadata = { title: 'السلة' };

/** The restaurant cart. It exists because the manifest selected `cart`. */
export default async function RestaurantCartPage() {
  const menu = await loadMenu();
  const name = menu.restaurant.name || 'المطعم';
  const palette = await loadSitePalette();
  return (
    <SignInGate storeName={name} palette={palette} marquee={['السلة', name]}>
      <BoldRestaurantCartPage restaurantName={name} palette={palette} />
    </SignInGate>
  );
}
