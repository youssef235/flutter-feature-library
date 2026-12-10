import type { Metadata } from 'next';
import { BoldSettingsPage } from '@/features/settings/presentation/bold/BoldSettingsPage';
import { loadSitePalette } from '@/lib/site-record';

export const metadata: Metadata = { title: 'الإعدادات' };

/** Settings: the auth component's own account page. */
export default async function AccountSettingsPage() {
  return <BoldSettingsPage palette={await loadSitePalette()} />;
}
