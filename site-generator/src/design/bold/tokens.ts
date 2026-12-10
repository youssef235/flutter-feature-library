/**
 * Direction 2, "Bold": layout tokens plus the colour bridge.
 *
 * The layout numbers live here and never change per palette. Colour arrives
 * as a BoldPalette, either one of the three shipped palettes or a palette
 * derived from a site's own brand colours (see withSiteTheme).
 */

import type { BoldPalette } from './palettes';

export const boldTokens = {
  type: {
    display: 'var(--font-kufi), system-ui, sans-serif',
    text: 'var(--font-plex-arabic), system-ui, sans-serif',
    displayPhone: '44px',
    displayWide: '64px',
    numeral: '40px',
    body: '15px',
    lineBody: '1.7',
  },
  space: { gutter: '18px', block: '26px', tight: '10px', desktopGutter: '40px' },
  radius: { pill: '999px', block: '18px' },
  motion: { dur: '620ms', ease: 'cubic-bezier(0.22, 1, 0.36, 1)', marquee: '22s' },
} as const;

function channels(hex: string): [number, number, number] | null {
  const h = hex.trim().replace(/^#/, '');
  if (!/^[0-9a-fA-F]{6}$/.test(h)) return null;
  return [
    parseInt(h.slice(0, 2), 16),
    parseInt(h.slice(2, 4), 16),
    parseInt(h.slice(4, 6), 16),
  ];
}

function rgba(hex: string, alpha: number): string {
  const c = channels(hex);
  if (!c) return `rgba(0, 0, 0, ${alpha})`;
  return `rgba(${c[0]}, ${c[1]}, ${c[2]}, ${alpha})`;
}

/** Relative luminance, used only to pick readable type on a brand colour. */
export function luminance(hex: string): number {
  const c = channels(hex);
  if (!c) return 0;
  const [r, g, b] = c.map((v) => {
    const s = v / 255;
    return s <= 0.03928 ? s / 12.92 : ((s + 0.055) / 1.055) ** 2.4;
  }) as [number, number, number];
  return 0.2126 * r + 0.7152 * g + 0.0722 * b;
}

export function readableOn(hex: string): string {
  return luminance(hex) > 0.42 ? '#0B0B0B' : '#FFFFFF';
}

/** The same record as CSS custom properties, applied at the route boundary. */
export function boldCssVariables(palette: BoldPalette): Record<string, string> {
  return {
    '--bd-ink': palette.ink,
    '--bd-forest': palette.ground,
    '--bd-paper': palette.onGround,
    '--bd-muted': palette.muted,
    '--bd-acid': palette.block,
    '--bd-on-acid': palette.onBlock,
    '--bd-action': palette.action,
    '--bd-on-action': palette.onAction,
    '--bd-hairline': rgba(palette.onGround, 0.18),
    '--bd-hairline-strong': rgba(palette.onGround, 0.3),
    '--bd-body-text': rgba(palette.onGround, 0.78),
    '--bd-on-block-soft': rgba(palette.onBlock, 0.62),
    '--bd-display': boldTokens.type.display,
    '--bd-text': boldTokens.type.text,
    '--bd-display-phone': boldTokens.type.displayPhone,
    '--bd-display-wide': boldTokens.type.displayWide,
    '--bd-numeral': boldTokens.type.numeral,
    '--bd-body': boldTokens.type.body,
    '--bd-line-body': boldTokens.type.lineBody,
    '--bd-gutter': boldTokens.space.gutter,
    '--bd-block': boldTokens.space.block,
    '--bd-tight': boldTokens.space.tight,
    '--bd-desktop-gutter': boldTokens.space.desktopGutter,
    '--bd-pill': boldTokens.radius.pill,
    '--bd-block-radius': boldTokens.radius.block,
    '--bd-dur': boldTokens.motion.dur,
    '--bd-ease': boldTokens.motion.ease,
    '--bd-marquee': boldTokens.motion.marquee,
  };
}

/**
 * A site's own brand colours override the default palette.
 *
 * `/api/v1/app-config` already carries `theme` for every app the platform
 * builds, so the website reads the same record the app does: the background
 * colour becomes the ground, the card colour (or the primary, when there is
 * no card colour) becomes the name block, and the primary colour becomes the
 * single accent. Type colours are derived from each surface by luminance, so
 * a customer never has to supply an on-colour. Anything missing falls back to
 * the palette it started from.
 */
export function withSiteTheme(
  base: BoldPalette,
  theme: { primaryColor?: string; secondaryColor?: string; cardColor?: string; backgroundColor?: string } | null,
): BoldPalette {
  if (!theme) return base;
  const ground = theme.backgroundColor ?? base.ground;
  // A card colour that matches the ground would dissolve the name block, so a
  // block with almost no contrast against the ground falls back to the primary
  // colour and then to the shipped palette.
  const candidate = theme.cardColor ?? theme.primaryColor ?? base.block;
  const block =
    Math.abs(luminance(candidate) - luminance(ground)) < 0.12
      ? theme.primaryColor && Math.abs(luminance(theme.primaryColor) - luminance(ground)) >= 0.12
        ? theme.primaryColor
        : base.block
      : candidate;
  const action = theme.primaryColor ?? theme.secondaryColor ?? base.action;
  return {
    ...base,
    ground,
    onGround: readableOn(ground),
    muted: rgba(readableOn(ground), 0.62),
    block,
    onBlock: readableOn(block),
    action,
    onAction: readableOn(action),
    ink: block,
  };
}
