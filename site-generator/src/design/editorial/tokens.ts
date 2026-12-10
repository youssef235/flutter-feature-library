/**
 * Direction 1, "Editorial": the token set for the restrained direction.
 *
 * Deliberately independent of src/design/tokens.ts (the app's Atelier scale).
 * Nothing here is inherited from the app, and nothing in the app reads it.
 * Values only: paper and ink, hairlines, one type scale, no shadow, no radius.
 */

export const editorialTokens = {
  color: {
    paper: '#FBFAF7',
    ink: '#17170F',
    muted: '#6E6A5F',
    rule: '#DFD9CB',
    wash: '#F1EDE3',
    accent: '#3B4A34',
  },
  type: {
    display: 'var(--font-naskh), serif',
    text: 'var(--font-plex-arabic), system-ui, sans-serif',
    kicker: '11px',
    displayPhone: '34px',
    displayWide: '46px',
    body: '16px',
    lineBody: '1.95',
  },
  space: { gutter: '22px', block: '38px', tight: '12px' },
  radius: { chip: '0px', button: '0px', image: '0px' },
  motion: { dur: '520ms', ease: 'cubic-bezier(0.16, 0.8, 0.28, 1)' },
} as const;

/** The same record as CSS custom properties, applied at the route boundary. */
export function editorialCssVariables(): Record<string, string> {
  return {
    '--ed-paper': editorialTokens.color.paper,
    '--ed-ink': editorialTokens.color.ink,
    '--ed-muted': editorialTokens.color.muted,
    '--ed-rule': editorialTokens.color.rule,
    '--ed-wash': editorialTokens.color.wash,
    '--ed-accent': editorialTokens.color.accent,
    '--ed-display': editorialTokens.type.display,
    '--ed-text': editorialTokens.type.text,
    '--ed-kicker': editorialTokens.type.kicker,
    '--ed-display-phone': editorialTokens.type.displayPhone,
    '--ed-display-wide': editorialTokens.type.displayWide,
    '--ed-body': editorialTokens.type.body,
    '--ed-line-body': editorialTokens.type.lineBody,
    '--ed-gutter': editorialTokens.space.gutter,
    '--ed-block': editorialTokens.space.block,
    '--ed-tight': editorialTokens.space.tight,
    '--ed-radius': editorialTokens.radius.chip,
    '--ed-dur': editorialTokens.motion.dur,
    '--ed-ease': editorialTokens.motion.ease,
  };
}
