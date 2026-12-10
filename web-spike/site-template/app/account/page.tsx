import type { Metadata } from 'next';
import { BoldProfilePage } from '@/features/profile/presentation/bold/BoldProfilePage';
import { loadSitePalette } from '@/lib/site-record';

export const metadata: Metadata = { title: 'بياناتي' };

/** The profile page: the auth component's own account page. */
export default async function AccountPage() {
  return <BoldProfilePage palette={await loadSitePalette()} />;
}
