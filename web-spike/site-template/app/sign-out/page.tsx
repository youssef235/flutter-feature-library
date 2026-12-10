import type { Metadata } from 'next';
import { BoldSignOutPage } from '@/features/app-auth/presentation/bold/BoldSignOutPage';
import { loadSitePalette } from '@/lib/site-record';

export const metadata: Metadata = { title: 'خروج' };

/** Sign out. It exists because the manifest selected auth. */
export default async function SignOutPage() {
  return <BoldSignOutPage palette={await loadSitePalette()} />;
}
