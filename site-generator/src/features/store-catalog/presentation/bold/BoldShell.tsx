'use client';

import type { ReactNode } from 'react';
import type { BoldPalette } from '@/design/bold/palettes';
import { BoldChrome } from '@/components/bold/BoldChrome';
import { useCart } from '@/features/store-cart/presentation/useCart';

type Props = {
  storeName: string;
  palette: BoldPalette;
  marquee: string[];
  children: ReactNode;
};

/**
 * The store's chrome: the shared one, with the store cart's own count in the
 * bar. The chrome itself knows nothing about carts.
 */
export function BoldShell({ storeName, palette, marquee, children }: Props) {
  const { count } = useCart();
  return (
    <BoldChrome storeName={storeName} palette={palette} marquee={marquee} cartCount={count}>
      {children}
    </BoldChrome>
  );
}
