import type { Metadata } from 'next';
import { SignInGate } from '@/components/bold/SignInGate';
import { BoldFavoritesPage } from '@/features/favorites/presentation/bold/BoldFavoritesPage';
import { noFavorites } from '@/features/favorites/domain/favorite';
import { loadSitePalette } from '@/lib/site-record';

export const metadata: Metadata = { title: 'المفضلة' };

/** Saved items. It exists because the manifest selected a favorites component. */
export default async function FavoritesPage() {
  const palette = await loadSitePalette();
  return (
    <SignInGate storeName="المفضلة" palette={palette} marquee={['المفضلة']}>
      <BoldFavoritesPage storeName="المفضلة" baked={noFavorites} palette={palette} />
    </SignInGate>
  );
}
