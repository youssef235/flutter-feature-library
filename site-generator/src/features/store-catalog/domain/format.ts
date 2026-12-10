/**
 * The site's number format lives in the shared kernel now (`@/lib/format`),
 * because the restaurant pages print prices with the same rules as the store.
 * Re-exported here so the store's own imports keep reading naturally.
 */
export {
  arabicDigits,
  formatAmount,
  formatCount,
  formatPrice,
  formatRating,
} from '@/lib/format';
