/** The swatch a colour name draws as. Unknown names get a neutral grey. */

const SWATCHES: Array<{ match: string[]; color: string }> = [
  { match: ['بنفسج'], color: '#8B5CF6' },
  { match: ['أزرق', 'سماوي'], color: '#0EA5E9' },
  { match: ['أبيض'], color: '#E5E7EB' },
  { match: ['أسود', 'كحلي'], color: '#111827' },
  { match: ['أحمر', 'وردي'], color: '#F43F5E' },
  { match: ['أخضر'], color: '#22C55E' },
  { match: ['بني', 'جمل'], color: '#92400E' },
  { match: ['رمادي'], color: '#64748B' },
  { match: ['بيج', 'كريمي'], color: '#E7D8C3' },
  { match: ['ذهبي'], color: '#C9A227' },
  { match: ['فضي'], color: '#C0C4C9' },
];

export function colorSwatch(label: string): string {
  const found = SWATCHES.find((entry) => entry.match.some((word) => label.includes(word)));
  return found?.color ?? '#64748B';
}
