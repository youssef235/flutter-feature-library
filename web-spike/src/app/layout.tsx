import type { Metadata } from 'next';
import { Alexandria, IBM_Plex_Sans_Arabic } from 'next/font/google';
import './globals.css';
import { scaleCssVariables } from '@/design/css';
import { cssVariableBlock, defaultTheme, themeCssVariables, type AppTheme } from '@/design/theme';
import { loadAppConfig } from '@/lib/app-config';

const display = Alexandria({ subsets: ['arabic'], weight: ['700'], variable: '--font-alexandria', display: 'swap' });
const text = IBM_Plex_Sans_Arabic({
  subsets: ['arabic'],
  weight: ['400', '600'],
  variable: '--font-plex-arabic',
  display: 'swap',
});

export const metadata: Metadata = {
  title: 'المتجر',
  description: 'متجر إلكتروني مبني على منصة بَنّاء',
};

/** The app's own theme record, resolved to CSS variables at build time. */
async function theme(): Promise<AppTheme> {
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
    <html lang="ar" dir="rtl" className={`${display.variable} ${text.variable}`}>
      <body>
        <style>{cssVariableBlock(variables)}</style>
        {children}
      </body>
    </html>
  );
}
