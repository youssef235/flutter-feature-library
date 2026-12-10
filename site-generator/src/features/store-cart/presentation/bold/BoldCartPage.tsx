'use client';

import type { BoldPalette } from '@/design/bold/palettes';
import { arabicDigits, formatPrice } from '@/features/store-catalog/domain/format';
import { BoldShell } from '@/features/store-catalog/presentation/bold/BoldShell';
import { paths } from '@/lib/paths';
import { BoldCartBody, type CartTotalView } from '@/features/cart/presentation/BoldCartBody';
import { useCartPage } from '../useCartPage';

type Props = { storeName: string; palette: BoldPalette };

/**
 * The store's cart: the store's own data layer, the shared cart page.
 *
 * Everything visible here comes from BoldCartBody, which the restaurant cart
 * renders too. This file is the adapter: it reads the store cart, formats the
 * store's totals, and hands the body its callbacks.
 */
export function BoldCartPage({ storeName, palette }: Props) {
  const { cart, ready, busy, error, setQuantity, remove, applyCoupon, removeCoupon } = useCartPage();

  const totals: CartTotalView[] = [
    { label: 'المجموع الفرعي', value: formatPrice(cart.subtotal) },
    ...(cart.seasonDiscount > 0
      ? [{ label: 'خصم تخفيضات الموسم', value: formatPrice(cart.seasonDiscount), tone: 'accent' as const }]
      : []),
    ...(cart.couponDiscount > 0
      ? [{ label: 'خصم الكود', value: formatPrice(cart.couponDiscount), tone: 'accent' as const }]
      : []),
    {
      label: 'الشحن',
      value: cart.needsCity ? 'بعد اختيار المدينة' : cart.shippingCost === 0 ? 'مجاني' : formatPrice(cart.shippingCost),
    },
    { label: 'الإجمالي', value: formatPrice(cart.total), tone: 'total' as const },
  ];

  return (
    <BoldShell storeName={storeName} palette={palette} marquee={['السلة', 'توصيل', 'استلام من الفرع']}>
      <BoldCartBody
        kicker="السلة"
        title="السلة"
        countLabel={
          cart.entries.length > 0 ? `${arabicDigits(String(cart.itemCount))} قطعة` : 'السلة فاضية'
        }
        totalLabel={formatPrice(cart.total)}
        ready={ready}
        busy={busy}
        error={error}
        lines={cart.entries.map((entry) => ({
          key: entry.id,
          name: entry.name,
          note: [entry.sizeLabel ? `مقاس ${entry.sizeLabel}` : '', entry.colorLabel].filter(Boolean).join(' · '),
          imageUrl: entry.imageUrl,
          quantity: entry.quantity,
          quantityLabel: arabicDigits(String(entry.quantity)),
          lineTotal: formatPrice(entry.lineTotal),
        }))}
        totals={totals}
        coupon={cart.couponCode ? { code: cart.couponCode, note: `الكود ${cart.couponCode}` } : null}
        emptyState={{
          title: 'سلتك فاضية',
          body: 'اختار حاجة من المتجر، وأي حاجة تحطها هنا تفضل محفوظة على حسابك لحد ما تخلص.',
          href: paths.home,
          label: 'اتفرج على المتجر',
        }}
        action={
          paths.checkout
            ? { href: paths.checkout, label: 'إتمام الشراء', priceLabel: formatPrice(cart.total) }
            : null
        }
        noActionNote={paths.checkout ? null : 'الدفع غير مفعّل في هذا الموقع.'}
        onQuantity={(key, quantity) => void setQuantity(key, quantity)}
        onRemove={(key) => void remove(key)}
        onApplyCoupon={(code) => void applyCoupon(code)}
        onRemoveCoupon={() => void removeCoupon()}
        removeLabel="شيل"
        couponPlaceholder="كود الخصم"
        couponApplyLabel="تطبيق"
        couponRemoveLabel="شيله"
        decrementLabel="أقل"
        incrementLabel="أكتر"
      />
    </BoldShell>
  );
}
