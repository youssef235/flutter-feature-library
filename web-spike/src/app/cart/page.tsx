import type { Metadata } from 'next';
import { CartView } from '@/features/store-cart/presentation/CartView';

export const metadata: Metadata = { title: 'السلة' };

export default function CartPage() {
  return <CartView />;
}
