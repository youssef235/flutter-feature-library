/** The few glyphs the store page draws, inline so the page ships no icon font. */

type IconProps = { size?: number; className?: string };

export function ChevronIcon({ size = 18, className }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.6" className={className} aria-hidden>
      <path d="M9 6l6 6-6 6" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );
}

export function CartIcon({ size = 20, className }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.5" className={className} aria-hidden>
      <path d="M3 4h2l2.4 10.4a1.5 1.5 0 001.5 1.1h7.7a1.5 1.5 0 001.5-1.2L20 7H6" strokeLinecap="round" strokeLinejoin="round" />
      <circle cx="10" cy="19" r="1.3" />
      <circle cx="17" cy="19" r="1.3" />
    </svg>
  );
}

export function HeartIcon({ size = 18, filled = false, className }: IconProps & { filled?: boolean }) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill={filled ? 'currentColor' : 'none'} stroke="currentColor" strokeWidth="1.5" className={className} aria-hidden>
      <path d="M12 20s-7-4.4-7-9.2A4.1 4.1 0 0112 8a4.1 4.1 0 017 2.8C19 15.6 12 20 12 20z" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );
}

export function StarIcon({ size = 13, className }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="currentColor" className={className} aria-hidden>
      <path d="M12 3.5l2.6 5.5 6 .8-4.4 4.2 1.1 6-5.3-2.9-5.3 2.9 1.1-6L3.4 9.8l6-.8z" />
    </svg>
  );
}

export function MinusIcon({ size = 16 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" aria-hidden>
      <path d="M5 12h14" strokeLinecap="round" />
    </svg>
  );
}

export function PlusIcon({ size = 16 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.8" aria-hidden>
      <path d="M12 5v14M5 12h14" strokeLinecap="round" />
    </svg>
  );
}

export function ClockIcon({ size = 14 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.5" aria-hidden>
      <circle cx="12" cy="12" r="8.5" />
      <path d="M12 7.5V12l3 2" strokeLinecap="round" />
    </svg>
  );
}

export function CashIcon({ size = 14 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.5" aria-hidden>
      <rect x="3" y="6.5" width="18" height="11" rx="1.5" />
      <circle cx="12" cy="12" r="2.4" />
    </svg>
  );
}

export function ReturnIcon({ size = 14 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.5" aria-hidden>
      <path d="M4 10a8 8 0 1114 5" strokeLinecap="round" />
      <path d="M4 5v5h5" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );
}

export function ShieldIcon({ size = 14 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.5" aria-hidden>
      <path d="M12 3.5l7 2.5v5.5c0 4-3 7-7 8.5-4-1.5-7-4.5-7-8.5V6z" strokeLinejoin="round" />
      <path d="M9 12l2 2 4-4" strokeLinecap="round" strokeLinejoin="round" />
    </svg>
  );
}

export function TagIcon({ size = 14 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.5" aria-hidden>
      <path d="M4 12.5V5a1 1 0 011-1h7.5L20 11.5 12.5 19z" strokeLinejoin="round" />
      <circle cx="8.5" cy="8.5" r="1.2" />
    </svg>
  );
}

export function RulerIcon({ size = 14 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.5" aria-hidden>
      <rect x="2.5" y="8" width="19" height="8" rx="1" />
      <path d="M7 8v3M11 8v4M15 8v3M19 8v4" strokeLinecap="round" />
    </svg>
  );
}

export function PaletteIcon({ size = 14 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.5" aria-hidden>
      <path d="M12 3.5a8.5 8.5 0 000 17c1.4 0 1.8-.9 1.4-1.9-.5-1.2.4-2.3 1.7-2.3h1.6a3.3 3.3 0 003.3-3.3A8.6 8.6 0 0012 3.5z" strokeLinejoin="round" />
      <circle cx="8.5" cy="10" r="1.1" />
      <circle cx="12" cy="7.6" r="1.1" />
      <circle cx="15.5" cy="9.4" r="1.1" />
    </svg>
  );
}

export function FireIcon({ size = 14 }: IconProps) {
  return (
    <svg width={size} height={size} viewBox="0 0 24 24" fill="none" stroke="currentColor" strokeWidth="1.5" aria-hidden>
      <path d="M12 20a5.5 5.5 0 005.5-5.5c0-4-3.2-5.6-3.2-8.5-2 1-2.6 2.7-2.6 4.2 0-1.9-1.4-3.2-2.6-4.2-1.3 1.6-2.6 3.2-2.6 5.6A5.5 5.5 0 0012 20z" strokeLinejoin="round" />
    </svg>
  );
}
