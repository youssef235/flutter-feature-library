/**
 * Design tokens for generated sites: values only, no layout.
 *
 * These are the same numbers the platform's design layer uses for generated
 * apps (the "Atelier" store language: hairlines instead of cards, one accent,
 * square type-led surfaces). A generated site and its app must read as one
 * product, so the site consumes the same scale rather than inventing one.
 */

export type ColorMode = 'light' | 'dark';

export const palettes = {
  light: {
    ink: '#111111',
    muted: '#5F5F5F',
    label: '#3D3D3D',
    line: 'rgba(17, 17, 17, 0.13)',
    placeholder: '#F0F0F0',
    surface: '#FFFFFF',
    page: '#FBF7F6',
    field: '#F2EDEC',
    onDark: '#F4EFE4',
    onDarkMuted: '#B4AB9C',
    danger: '#B3261E',
  },
  dark: {
    ink: '#F4EFE4',
    muted: '#9C9385',
    label: '#CFC7B8',
    line: 'rgba(244, 239, 228, 0.15)',
    placeholder: '#1D1B18',
    surface: '#1B1917',
    page: '#121110',
    field: '#232120',
    onDark: '#F4EFE4',
    onDarkMuted: '#B4AB9C',
    danger: '#E08D80',
  },
} as const;

/**
 * The accent a generated site falls back to when the owner's brand colour
 * carries no chroma of its own: a black or white brand is a type colour, and a
 * button painted in it reads as plain black text.
 */
export const fallbackAccent: Record<ColorMode, string> = {
  light: '#B24A21',
  dark: '#D3775A',
};

/** Below this spread between the channels, a colour counts as neutral. */
export const neutralChromaThreshold = 0.06;

export const space = {
  x1: 4,
  x2: 8,
  x3: 12,
  x4: 16,
  x5: 20,
  x6: 24,
  x8: 32,
  gutter: 20,
  section: 20,
} as const;

export const radius = {
  none: 0,
  action: 2,
  badge: 6,
  small: 8,
  card: 14,
  large: 20,
  pill: 999,
} as const;

export type TypeRole = 'display' | 'text';

export type TypeStyle = {
  size: number;
  lineHeight: number;
  weight: number;
  tracking: string;
  family: TypeRole;
};

/** The app's type scale, in the same sizes a generated app draws with. */
export const typeScale = {
  displayXl: { size: 27, lineHeight: 34 / 27, weight: 700, tracking: '-0.02em', family: 'display' },
  brand: { size: 24, lineHeight: 1.25, weight: 700, tracking: '-0.02em', family: 'display' },
  section: { size: 14.5, lineHeight: 22 / 14.5, weight: 600, tracking: '-0.01em', family: 'text' },
  bodyStrong: { size: 12.5, lineHeight: 18 / 12.5, weight: 600, tracking: '0', family: 'text' },
  body: { size: 12, lineHeight: 17 / 12, weight: 400, tracking: '0', family: 'text' },
  label: { size: 11, lineHeight: 15 / 11, weight: 400, tracking: '0', family: 'text' },
  micro: { size: 11, lineHeight: 15 / 11, weight: 500, tracking: '0', family: 'text' },
  price: { size: 15, lineHeight: 20 / 15, weight: 700, tracking: '0', family: 'text' },
  badge: { size: 11, lineHeight: 15 / 11, weight: 700, tracking: '0', family: 'text' },
} as const satisfies Record<string, TypeStyle>;
