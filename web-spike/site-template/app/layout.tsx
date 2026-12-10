import type { Metadata } from 'next';
import '@/design/fonts.css';
import './globals.css';
import { scaleCssVariables } from '@/design/css';
import { cssVariableBlock, defaultTheme, themeCssVariables, type AppTheme } from '@/design/theme';
import { loadAppConfig } from '@/lib/app-config';
import { themeAsAppConfig } from '@/lib/manifest';


export const metadata: Metadata = {
  title: 'المتجر',
  description: 'متجر إلكتروني مبني على منصة بَنّاء',
};

/** The app's theme: from the manifest the build was handed, or the app's own record. */
async function theme(): Promise<AppTheme> {
  const fromManifest = themeAsAppConfig();
  if (fromManifest) {
    return {
      ...defaultTheme,
      mode: fromManifest.mode ?? defaultTheme.mode,
      primaryColor: fromManifest.primaryColor ?? defaultTheme.primaryColor,
      secondaryColor: fromManifest.secondaryColor ?? defaultTheme.secondaryColor,
      cardColor: fromManifest.cardColor ?? defaultTheme.cardColor,
      backgroundColor: fromManifest.backgroundColor ?? defaultTheme.backgroundColor,
    };
  }
  try {
    const config = await loadAppConfig();
    return {
      ...defaultTheme,
      mode: config.theme?.mode ?? defaultTheme.mode,
      primaryColor: config.theme?.primaryColor ?? defaultTheme.primaryColor,
      secondaryColor: config.theme?.secondaryColor ?? defaultTheme.secondaryColor,
      cardColor: config.theme?.cardColor ?? defaultTheme.cardColor,
      backgroundColor: config.theme?.backgroundColor ?? defaultTheme.backgroundColor,
    };
  } catch {
    return defaultTheme;
  }
}

export default async function RootLayout({ children }: { children: React.ReactNode }) {
  const variables = { ...scaleCssVariables(), ...themeCssVariables(await theme()) };

  return (
    <html lang="ar" dir="rtl">
      <body>
        <style>{cssVariableBlock(variables)}</style>
        {children}
      </body>
    </html>
  );
}
