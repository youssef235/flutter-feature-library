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
    '${ordersDigits(amount.round().toString())} ج';

const Color ordersAmber = Color(0xFFFBBF24);
const Color ordersGreen = Color(0xFF34D399);
const Color ordersRed = Color(0xFFF87171);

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
    final color = switch (status) {
      OrderStatus.delivered => ordersGreen,
      OrderStatus.cancelled => ordersRed,
      _ => ordersAmber,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .15),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Text(status.arabicLabel,
          style: TextStyle(
              fontSize: 10, fontWeight: FontWeight.w800, color: color)),
    );
  }
}

/// A heading used above checkout sections.
class OrdersHeading extends StatelessWidget {
  const OrdersHeading(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 10, top: 6),
        child: Text(text,
            style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: Midnight.ink)),
      );
}
