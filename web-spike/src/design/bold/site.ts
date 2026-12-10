/**
 * The site record: which palette a store site uses, and the store's own brand
 * colours. One field, one theme record, resolved once at the route boundary.
 *
 * A site that has not chosen a palette gets mono. An id the code does not ship
 * also gets mono, never a broken page: the palette is a preference, not a
 * precondition.
 */

import { boldPalettes, paletteById, type BoldPalette } from './palettes';
import { withSiteTheme } from './tokens';

/** The palette every new site starts on. */
export const defaultSitePaletteId = 'mono';

export type SiteTheme = {
  primaryColor?: string;
  secondaryColor?: string;
  cardColor?: string;
  backgroundColor?: string;
} | null;

export type SiteRecord = {
  /** The site's palette choice, e.g. `mono`, `olive`, `navy`. */
  paletteId: string;
  /** The store's own colours, as `/api/v1/app-config` carries them. */
  theme: SiteTheme;
};

export function resolveSitePalette(record: Partial<SiteRecord> | null | undefined): BoldPalette {
  const base =
    paletteById(record?.paletteId ?? '') ??
    paletteById(defaultSitePaletteId) ??
    boldPalettes[0];
  return withSiteTheme(base, record?.theme ?? null);
}
