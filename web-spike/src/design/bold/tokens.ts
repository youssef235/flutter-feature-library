/**
 * Direction 2, "Bold": the token set for the colour-block direction.
 *
 * Its own values, its own type scale, its own motion. Shares no value with
 * src/design/tokens.ts or with the editorial direction.
 */

export const boldTokens = {
  color: {
    ink: '#0C0D0A',
    forest: '#10301F',
    acid: '#D8FF3C',
    paper: '#F6F4EC',
    muted: '#9BA08F',
    onAcid: '#0C0D0A',
  },
  type: {
    display: 'var(--font-kufi), system-ui, sans-serif',
    text: 'var(--font-plex-arabic), system-ui, sans-serif',
    displayPhone: '44px',
    displayWide: '72px',
    numeral: '40px',
    body: '15px',
    lineBody: '1.7',
  },
  space: { gutter: '18px', block: '26px', tight: '10px' },
  radius: { pill: '999px', block: '18px' },
  motion: { dur: '620ms', ease: 'cubic-bezier(0.22, 1, 0.36, 1)', marquee: '22s' },
} as const;

export function boldCssVariables(): Record<string, string> {
  return {
    '--bd-ink': boldTokens.color.ink,
    '--bd-forest': boldTokens.color.forest,
    '--bd-acid': boldTokens.color.acid,
    '--bd-paper': boldTokens.color.paper,
    '--bd-muted': boldTokens.color.muted,
    '--bd-on-acid': boldTokens.color.onAcid,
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
    '--bd-pill': boldTokens.radius.pill,
    '--bd-block-radius': boldTokens.radius.block,
    '--bd-dur': boldTokens.motion.dur,
    '--bd-ease': boldTokens.motion.ease,
    '--bd-marquee': boldTokens.motion.marquee,
  };
}
