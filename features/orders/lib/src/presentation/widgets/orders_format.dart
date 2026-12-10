import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/order.dart';

/// Western digits -> Arabic-Indic, matching the designs' numbers.
String ordersDigits(String value) {
  const d = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return value.split('').map((c) {
    final i = '0123456789'.indexOf(c);
    return i < 0 ? c : d[i];
  }).join();
}

/// 305 -> "٣٠٥ ج".
String ordersPrice(num amount) =>
    '${ordersDigits(amount.round().toString())} ج.م';

const Color ordersAmber = SemanticColors.warning;
const Color ordersGreen = SemanticColors.success;
const Color ordersRed = SemanticColors.danger;

/// Dish glyph from a line's name (Material stand-in for the design art).
IconData orderLineIcon(String name) {
  if (name.contains('برجر')) return Icons.lunch_dining;
  if (name.contains('شاورما')) return Icons.kebab_dining;
  if (name.contains('بيتزا')) return Icons.local_pizza;
  if (name.contains('بطاطس') || name.contains('أجنحة')) {
    return Icons.fastfood;
  }
  if (name.contains('شيك') || name.contains('بيبسي')) {
    return Icons.local_drink_outlined;
  }
  return Icons.restaurant;
}

/// The amber glyph tile used across the orders screens.
class OrderGlyph extends StatelessWidget {
  const OrderGlyph({super.key, required this.icon, this.size = 44});

  final IconData icon;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: const Color(0x33FBBF24),
      borderRadius: BorderRadius.circular(size * .3),
    ),
    child: Icon(icon, size: size * .5, color: ordersAmber),
  );
}

/// Status pill colors: amber on the way, green delivered, red cancelled.
class StatusPill extends StatelessWidget {
  const StatusPill({super.key, required this.status});

  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    // r12: a filled chip, not an outline — soft tint behind, strong ink on
    // top, 9/800, radius 8.
    final (Color bg, Color fg) = switch (status) {
      OrderStatus.delivered => (
        const Color(0xFF30A46C).withValues(alpha: .13),
        const Color(0xFF1E7A4B),
      ),
      OrderStatus.cancelled => (
        const Color(0xFFE5484D).withValues(alpha: .12),
        const Color(0xFFB3261E),
      ),
      _ => (
        scheme.primary.withValues(alpha: .13),
        scheme.primary,
      ),
    };
    return Container(
      key: Key('orders.status.${status.name}'),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.arabicLabel,
        style: text.labelLarge?.copyWith(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: fg,
        ),
      ),
    );
  }
}

/// A heading above a checkout section. With a [number] it draws the 18px
/// square outline the numbered sections use.
class OrdersHeading extends StatelessWidget {
  const OrdersHeading(this.text, {super.key, this.number});

  final String text;
  final int? number;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final styles = Theme.of(context).textTheme;
    final title = Text(
      text,
      style: styles.titleMedium?.copyWith(color: scheme.onSurface),
    );
    if (number == null) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 10, top: 6),
        child: title,
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 10, top: 6),
      child: Row(
        children: [
          Container(
            width: 18,
            height: 18,
            alignment: Alignment.center,
            decoration:
                BoxDecoration(border: Border.all(color: scheme.outlineVariant)),
            child: Text(
              ordersDigits('$number'),
              style: styles.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
          const SizedBox(width: 8),
          title,
        ],
      ),
    );
  }
}
