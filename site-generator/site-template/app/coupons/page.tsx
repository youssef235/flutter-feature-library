import type { Metadata } from 'next';
import { SignInGate } from '@/components/bold/SignInGate';
import { BoldCouponsPage } from '@/features/coupons/presentation/bold/BoldCouponsPage';
import { emptyWallet } from '@/features/coupons/domain/coupon';
import { loadSitePalette } from '@/lib/site-record';

export const metadata: Metadata = { title: 'كوبوناتي' };

/** The coupon wallet. It exists because the manifest selected `store_coupons`. */
export default async function CouponsPage() {
  const palette = await loadSitePalette();
  return (
    <SignInGate storeName="كوبوناتي" palette={palette} marquee={['كوبوناتي']}>
      <BoldCouponsPage storeName="كوبوناتي" baked={emptyWallet} palette={palette} />
    </SignInGate>
  );
}
