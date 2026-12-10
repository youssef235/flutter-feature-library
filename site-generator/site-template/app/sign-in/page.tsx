import type { Metadata } from 'next';
import { BoldAuthPage } from '@/features/app-auth/presentation/bold/BoldAuthPage';
import { loadSitePalette } from '@/lib/site-record';

export const metadata: Metadata = { title: 'تسجيل الدخول' };

/** Sign in. It exists because the manifest selected auth. */
export default async function SignInPage() {
  return <BoldAuthPage palette={await loadSitePalette()} mode="sign-in" />;
}
