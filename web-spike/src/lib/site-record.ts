/**
 * Builds the site's colours from its two inputs: the palette the manifest
 * carries (read at build time, changes only on a rebuild) and the app's theme
 * (read at runtime, a colour change shows without one).
 *
 * Server-side only; pages receive the resolved palette as a prop.
 */

import type { BoldPalette } from '@/design/bold/palettes';
import { withSiteTheme } from '@/design/bold/tokens';
import { loadAppConfig } from './app-config';
import { siteConfig } from './config';
import { themeAsAppConfig } from './manifest';
import { manifestBasePalette } from './site-palette';

export async function loadSitePalette(): Promise<BoldPalette> {
  const base = manifestBasePalette(siteConfig.paletteId);
  const fromManifest = themeAsAppConfig();
  // A site whose manifest carries no theme asks the app once at build time;
  // the browser re-reads it on every visit (see useRuntimePalette).
  const config = fromManifest ? null : await loadAppConfig().catch(() => null);
  return withSiteTheme(base, fromManifest ?? config?.theme ?? null);
}
