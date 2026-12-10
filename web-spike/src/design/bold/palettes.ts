/**
 * The bold direction's palettes: colour only.
 *
 * A palette names no layout, no type, no spacing. Swapping one for another
 * changes the page's colours and nothing else, which is what makes a
 * customer's own brand colours a drop-in.
 */

export type BoldPalette = {
  id: string;
  label: string;
  /** The page ground. */
  ground: string;
  /** Type on the ground. */
  onGround: string;
  /** Secondary type on the ground. */
  muted: string;
  /** The block that carries the product name. */
  block: string;
  /** Type inside that block. */
  onBlock: string;
  /** The one accent: badge, marquee, selected chip, price in a card, the action. */
  action: string;
  /** Type on the accent. */
  onAction: string;
  /** Image placeholder ground. */
  ink: string;
};

export const boldPalettes: BoldPalette[] = [
  {
    id: 'mono',
    label: 'أبيض وأسود · لمسة واحدة',
    ground: '#FFFFFF',
    onGround: '#0B0B0B',
    muted: '#767676',
    block: '#0B0B0B',
    onBlock: '#FFFFFF',
    action: '#FF3B14',
    onAction: '#FFFFFF',
    ink: '#0B0B0B',
  },
  {
    id: 'olive',
    label: 'بيج دافئ · زيتوني غامق',
    ground: '#EFE6D6',
    onGround: '#1B1F16',
    muted: '#6F6A57',
    block: '#2E3B24',
    onBlock: '#F3EAD9',
    action: '#2E3B24',
    onAction: '#F3EAD9',
    ink: '#2E3B24',
  },
  {
    id: 'navy',
    label: 'كحلي غامق · برتقالي محروق',
    ground: '#101F33',
    onGround: '#F2EDE4',
    muted: '#93A3B6',
    block: '#F2EDE4',
    onBlock: '#101F33',
    action: '#C8542A',
    onAction: '#FFF6EC',
    ink: '#0A1522',
  },
];

export const defaultBoldPalette = boldPalettes[0];

export function paletteById(id: string): BoldPalette | null {
  return boldPalettes.find((palette) => palette.id === id) ?? null;
}
