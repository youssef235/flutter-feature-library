/**
 * The token scale as CSS custom properties. Components read variables, so the
 * same stylesheet serves any generated site and only the values change.
 */

import { radius, space, typeScale } from './tokens';

export function scaleCssVariables(): Record<string, string> {
  const vars: Record<string, string> = {};

  for (const [name, value] of Object.entries(space)) {
    vars[`--space-${name}`] = `${value}px`;
  }
  for (const [name, value] of Object.entries(radius)) {
    vars[`--radius-${name}`] = `${value}px`;
  }
  for (const [role, style] of Object.entries(typeScale)) {
    vars[`--fs-${role}`] = `${style.size}px`;
    vars[`--lh-${role}`] = `${style.lineHeight}`;
    vars[`--fw-${role}`] = `${style.weight}`;
    vars[`--ls-${role}`] = style.tracking;
  }

  return vars;
}
