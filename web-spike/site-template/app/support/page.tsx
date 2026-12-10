import type { Metadata } from 'next';
import { SignInGate } from '@/components/bold/SignInGate';
import { BoldSupportPage } from '@/features/support/presentation/bold/BoldSupportPage';
import { noMessages } from '@/features/support/domain/support';
import { loadSitePalette } from '@/lib/site-record';

export const metadata: Metadata = { title: 'خدمة العملاء' };

/** The conversation with the shop. It exists because the manifest selected a support component. */
export default async function SupportPage() {
  const palette = await loadSitePalette();
  return (
    <SignInGate storeName="خدمة العملاء" palette={palette} marquee={['خدمة العملاء']}>
      <BoldSupportPage storeName="خدمة العملاء" baked={noMessages} palette={palette} />
    </SignInGate>
  );
}
