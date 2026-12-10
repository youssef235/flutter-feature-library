'use client';

import type { BoldPalette } from '@/design/bold/palettes';
import { BoldChrome } from '@/components/bold/BoldChrome';
import { BoldCartBody, type CartTotalView } from '@/features/cart/presentation/BoldCartBody';
import { arabicDigits, formatPrice } from '@/lib/format';
import { paths } from '@/lib/paths';
import { lineKey, lineTotal } from '../../domain/restaurant-cart';
import { useRestaurantCartPage } from '../useRestaurantCartPage';

type Props = { restaurantName: string; palette: BoldPalette };

/**
 * The restaurant's cart. Same page as the store's, different data: the lines
 * are dishes, the totals carry a service fee, and the cart is written whole.
 */
export function BoldRestaurantCartPage({ restaurantName, palette }: Props) {
  const { cart, ready, busy, error, setQuantity, remove, applyCoupon, removeCoupon } =
    useRestaurantCartPage();
  const count = cart.entries.reduce((sum, line) => sum + line.quantity, 0);

  const totals: CartTotalView[] = [
    { label: 'المجموع الفرعي', value: formatPrice(cart.subtotal) },
    ...(cart.discount > 0
      ? [{ label: 'الخصم', value: formatPrice(cart.discount), tone: 'accent' as const }]
      : []),
    { label: 'خدمة التوصيل', value: formatPrice(cart.serviceFee) },
    {
      label: 'التوصيل',
      value: cart.needsCity
        ? 'بعد تحديد العنوان'
        : cart.shippingCost === 0
          ? 'مجاني'
          : formatPrice(cart.shippingCost),
    },
    { label: 'الإجمالي', value: formatPrice(cart.total), tone: 'total' as const },
  ];

  return (
    <BoldChrome
      storeName={restaurantName}
      palette={palette}
      marquee={['السلة', restaurantName]}
      cartCount={count}
    >
      <BoldCartBody
        kicker="السلة"
        title="السلة"
        countLabel={cart.entries.length > 0 ? `${arabicDigits(String(count))} صنف` : 'السلة فاضية'}
        totalLabel={formatPrice(cart.total)}
        ready={ready}
        busy={busy}
        error={error}
        lines={cart.entries.map((line) => ({
          key: lineKey(line),
          name: line.itemName,
          note: [line.sizeLabel, ...line.extraLabels].filter(Boolean).join(' · '),
          imageUrl: null,
          quantity: line.quantity,
          quantityLabel: arabicDigits(String(line.quantity)),
          lineTotal: formatPrice(lineTotal(line)),
        }))}
        totals={totals}
        coupon={
          cart.coupon
            ? {
                code: cart.coupon.code,
                note: `الكود ${cart.coupon.code} · خصم ${arabicDigits(String(cart.coupon.percentOff))}٪`,
              }
            : null
        }
        emptyState={{
          title: 'سلتك فاضية',
          body: 'اختار من المنيو، وكل حاجة تحطها هنا بتتحفظ على حسابك لحد ما تخلص طلبك.',
          href: paths.home,
          label: 'افتح المنيو',
        }}
        action={null}
        noActionNote="تأكيد الطلب بيتم من التطبيق في الوقت الحالي."
        onQuantity={setQuantity}
        onRemove={remove}
        onApplyCoupon={applyCoupon}
        onRemoveCoupon={removeCoupon}
        removeLabel="شيل"
        couponPlaceholder="كود الخصم"
        couponApplyLabel="تطبيق"
        couponRemoveLabel="شيله"
        decrementLabel="أقل"
        incrementLabel="أكتر"
      />
    </BoldChrome>
  );
}
