/**
 * Turns one app's theme record (the same `theme` object the backend returns in
 * `/api/v1/app-config`) into CSS custom properties, so a generated site is
 * themed by data and every component reads variables instead of literals.
 */

import {
  fallbackAccent,
  neutralChromaThreshold,
  palettes,
  type ColorMode,
} from './tokens';

export type AppTheme = {
  mode: ColorMode;
  primaryColor: string;
  secondaryColor: string;
  cardColor: string;
  backgroundColor: string;
};

export const defaultTheme: AppTheme = {
  mode: 'light',
  primaryColor: '#111418',
  secondaryColor: '#6B7280',
  cardColor: '#FFFFFF',
  backgroundColor: '#FFFFFF',
};

type Rgb = { r: number; g: number; b: number };

function parseHex(hex: string | undefined | null): Rgb | null {
  if (!hex) return null;
  const h = hex.trim().replace(/^#/, '');
  if (!/^[0-9a-fA-F]{6}$/.test(h)) return null;
  return {
    r: parseInt(h.slice(0, 2), 16),
    g: parseInt(h.slice(2, 4), 16),
    b: parseInt(h.slice(4, 6), 16),
  };
}

function toHex({ r, g, b }: Rgb): string {
  const part = (v: number) => Math.round(Math.min(255, Math.max(0, v))).toString(16).padStart(2, '0');
  return `#${part(r)}${part(g)}${part(b)}`;
}

function darken(color: Rgb, amount: number): Rgb {
  return {
    r: color.r * (1 - amount),
    g: color.g * (1 - amount),
    b: color.b * (1 - amount),
  };
}

function channel(value: number): number {
  const v = value / 255;
  return v <= 0.03928 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4;
}

function luminance({ r, g, b }: Rgb): number {
  return 0.2126 * channel(r) + 0.7152 * channel(g) + 0.0722 * channel(b);
}

/** Contrast of white type on this colour. */
function contrastOnWhite(color: Rgb): number {
  return 1.05 / (luminance(color) + 0.05);
}

function isNeutral({ r, g, b }: Rgb): boolean {
  const hi = Math.max(r, g, b) / 255;
  const lo = Math.min(r, g, b) / 255;
  return hi - lo < neutralChromaThreshold;
}

export type ResolvedTheme = {
  mode: ColorMode;
  /** Page canvas and surfaces. */
  bg: string;
  surface: string;
  field: string;
  /** Type. */
  ink: string;
  muted: string;
  label: string;
  line: string;
  placeholder: string;
  /** The owner's brand, and the colour actions are painted in. */
  brand: string;
  action: string;
  onAction: string;
  /** Anything printed on the brand (headers, badges on a brand fill). */
  onBrand: string;
  danger: string;
};

export function resolveTheme(theme: AppTheme): ResolvedTheme {
  const base = palettes[theme.mode];
  const primary = parseHex(theme.primaryColor) ?? parseHex(fallbackAccent[theme.mode])!;
  const action = isNeutral(primary) ? parseHex(fallbackAccent[theme.mode])! : primary;

  // The brand darkens only until white type on it clears 4.5:1.
  let brand = primary;
  for (let i = 0; i < 24 && contrastOnWhite(brand) < 4.5; i += 1) {
    brand = darken(brand, 0.06);
  }

  return {
    mode: theme.mode,
    bg: theme.backgroundColor || base.surface,
    surface: theme.cardColor || base.surface,
    field: base.field,
    ink: base.ink,
    muted: base.muted,
    label: base.label,
    line: base.line,
    placeholder: base.placeholder,
    brand: toHex(brand),
    action: toHex(action),
    onAction: theme.backgroundColor || base.surface,
    onBrand: '#FFFFFF',
    danger: base.danger,
  };
}

/** The resolved theme as CSS custom properties, ready to inline on `<html>`. */
export function themeCssVariables(theme: AppTheme): Record<string, string> {
  const resolved = resolveTheme(theme);
  return {
    '--color-bg': resolved.bg,
    '--color-surface': resolved.surface,
    '--color-field': resolved.field,
    '--color-ink': resolved.ink,
    '--color-muted': resolved.muted,
    '--color-label': resolved.label,
    '--color-line': resolved.line,
    '--color-placeholder': resolved.placeholder,
    '--color-brand': resolved.brand,
    '--color-action': resolved.action,
    '--color-on-action': resolved.onAction,
    '--color-on-brand': resolved.onBrand,
    '--color-danger': resolved.danger,
  };
}

export function cssVariableBlock(vars: Record<string, string>): string {
  return `:root{${Object.entries(vars)
    .map(([name, value]) => `${name}:${value}`)
    .join(';')}}`;
}
