import type { Metadata } from 'next';
import { SignInGate } from '@/components/bold/SignInGate';
import { BoldLoyaltyPage } from '@/features/loyalty/presentation/bold/BoldLoyaltyPage';
import { emptyLoyalty } from '@/features/loyalty/domain/loyalty';
import { loadSitePalette } from '@/lib/site-record';

export const metadata: Metadata = { title: 'نقاطي' };

/** Points and rewards. It exists because the manifest selected `loyalty`. */
export default async function LoyaltyPage() {
  const palette = await loadSitePalette();
  return (
    <SignInGate storeName="نقاطي" palette={palette} marquee={['نقاطي']}>
      <BoldLoyaltyPage storeName="نقاطي" baked={emptyLoyalty} palette={palette} />
    </SignInGate>
  );
}
