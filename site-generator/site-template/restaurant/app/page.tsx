import type { Metadata } from 'next';
import { BoldRestaurantHome } from '@/features/restaurant-catalog/presentation/bold/BoldRestaurantHome';
import { loadMenu } from '@/lib/restaurant-source';
import { loadSitePalette } from '@/lib/site-record';

export const metadata: Metadata = { title: 'المنيو' };

/** A restaurant's front page. It exists because the manifest selected `catalog`. */
export default async function RestaurantHomePage() {
  const menu = await loadMenu();
  return <BoldRestaurantHome menu={menu} palette={await loadSitePalette()} />;
}
