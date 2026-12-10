import type { Metadata } from 'next';
import { BoldAddressesPage } from '@/features/addresses/presentation/bold/BoldAddressesPage';
import { loadSitePalette } from '@/lib/site-record';

export const metadata: Metadata = { title: 'العناوين' };

/** Saved addresses. It exists because the manifest selected addresses. */
export default async function AccountAddressesPage() {
  return <BoldAddressesPage palette={await loadSitePalette()} />;
}
