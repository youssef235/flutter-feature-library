/**
 * Builds the site's palette from its two inputs: the palette chosen for this
 * site (site config) and the store's own theme record (the app's own config).
 * Server-side only; pages receive the resolved palette as a prop.
 */

import type { BoldPalette } from '@/design/bold/palettes';
import { resolveSitePalette } from '@/design/bold/site';
import { loadAppConfig } from './app-config';
import { siteConfig } from './config';

export async function loadSitePalette(): Promise<BoldPalette> {
  const config = await loadAppConfig().catch(() => null);
  return resolveSitePalette({ paletteId: siteConfig.paletteId, theme: config?.theme ?? null });
}
