/**
 * The manifest's palette, turned into the design's colour record.
 *
 * The platform hands three colours (ground, type, accent) and a name. The
 * design's palette needs a few more derived values, so they are computed here
 * once rather than in every component: a muted type colour blended from the
 * two, and readable type on the accent.
 */

import { defaultBoldPalette, paletteById, type BoldPalette } from '@/design/bold/palettes';
import { readableOn, withSiteTheme } from '@/design/bold/tokens';
import { siteManifest, themeAsAppConfig } from './manifest';

function channels(hex: string): [number, number, number] | null {
  const h = hex.trim().replace(/^#/, '');
  if (!/^[0-9a-fA-F]{6}$/.test(h)) return null;
  return [parseInt(h.slice(0, 2), 16), parseInt(h.slice(2, 4), 16), parseInt(h.slice(4, 6), 16)];
}

/** `weight` of the second colour over the first, in sRGB. */
function blend(first: string, second: string, weight: number): string {
  const a = channels(first);
  const b = channels(second);
  if (!a || !b) return first;
  const mix = a.map((value, index) => Math.round(value * (1 - weight) + b[index] * weight));
  return `#${mix.map((value) => value.toString(16).padStart(2, '0')).join('').toUpperCase()}`;
}

/** The palette the manifest carries, or null when it carries no colours. */
export function paletteFromManifest(): BoldPalette | null {
  const palette = siteManifest.palette;
  if (!palette || typeof palette === 'string') return null;
  const { background, text, accent } = palette;
  if (!background || !text || !accent) return null;
  return {
    id: palette.name ?? 'site',
    label: palette.name ?? 'site',
    ground: background,
    onGround: text,
    muted: blend(text, background, 0.45),
    block: text,
    onBlock: background,
    action: accent,
    onAction: readableOn(accent),
    ink: text,
  };
}

/**
 * The site's colours before any theme override: the manifest's palette, or a
 * shipped palette when a site has none (the palette demos and the experiment
 * site's earlier builds).
 */
export function manifestBasePalette(paletteId?: string): BoldPalette {
  return paletteFromManifest() ?? paletteById(paletteId ?? '') ?? defaultBoldPalette;
}

/**
 * The colours a page paints with before any runtime answer: the manifest's
 * palette with the manifest's theme over it. A client page that has no server
 * boundary to resolve it on uses this, then refreshes from `/app-config`.
 */
export function builtPalette(paletteId?: string): BoldPalette {
  return withSiteTheme(manifestBasePalette(paletteId), themeAsAppConfig());
}
