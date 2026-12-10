/**
 * Arabic-Indic digits and one price format, so every page of a generated site
 * prints numbers the way the app does.
 */

const ARABIC_DIGITS = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

export function arabicDigits(value: string): string {
  return value.replace(/[0-9]/g, (digit) => ARABIC_DIGITS[Number(digit)]);
}

export function formatAmount(price: number): string {
  const whole = Math.round(price).toString();
  const grouped = whole.replace(/(\d)(?=(\d{3})+(?!\d))/g, '$1٬');
  return arabicDigits(grouped);
}

export function formatPrice(price: number): string {
  return `${formatAmount(price)} ج.م`;
}

export function formatCount(value: number): string {
  return formatAmount(value);
}

export function formatRating(value: number): string {
  return arabicDigits(value.toFixed(1)).replace('.', '٫');
}
