import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/order.dart';

/// The app's digits, from its own language setting.
String ordersDigits(String value) => AppMoney.digits(value);

/// A price in the app's own currency.
String ordersPrice(num amount) => AppMoney.price(amount);

const Color ordersAmber = SemanticColors.warning;
const Color ordersGreen = SemanticColors.success;
const Color ordersRed = SemanticColors.danger;

/// True when [lowered] names one of [words]. Arabic writes the article on the
/// word («البرجر»), so an Arabic word is looked for inside the name; a Latin
/// word has to be a whole word, or «Chocolate Cake» reads as a cola.
bool _says(String lowered, List<String> words) {
  final tokens = lowered.split(_latinSplit).toSet();
  return words.any((w) => _arabicLetter.hasMatch(w)
      ? lowered.contains(w)
      : tokens.contains(w));
}

final _arabicLetter = RegExp(r'[\u0600-\u06FF]');
final _latinSplit = RegExp(r'[^a-z0-9]+');

/// Dish glyph from a line's name (Material stand-in for the design art).
///
/// A catalogue is written in the app's own language, so the name is matched
/// in both: an English menu's «Classic Burger» used to get the generic glyph
/// while the same dish written in Arabic got the burger one.
IconData orderLineIcon(String name) {
  final lowered = name.toLowerCase();
  bool says(List<String> words) => _says(lowered, words);
  if (says(['برجر', 'burger'])) return Icons.lunch_dining;
  if (says(['شاورما', 'shawarma'])) return Icons.kebab_dining;
  if (says(['بيتزا', 'pizza'])) return Icons.local_pizza;
  if (says(['بطاطس', 'أجنحة', 'fries', 'wings'])) {
    return Icons.fastfood;
  }
  if (says(['شيك', 'بيبسي', 'shake', 'pepsi', 'cola'])) {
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
      // The same amber the glyph is drawn in, as a tint instead of a literal:
      // 0x33FBBF24 was the warning colour at 20% written out by hand.
      color: SemanticColors.warning.withValues(alpha: .2),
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
    // r12: a filled chip, not an outline — soft tint behind, strong ink on
    // top, 9/800, radius 8.
    // The dark inks below were picked against a white page: on the dark canvas
    // the delivered and cancelled pills came out as near-black text on a
    // near-black chip. The ink follows the mode now, the tint stays the same
    // colour in both.
    final dark = !MidnightThemeConfig.light;
    final (Color bg, Color fg) = switch (status) {
      OrderStatus.delivered => (
        const Color(0xFF30A46C).withValues(alpha: .13),
        dark ? SemanticColors.success : const Color(0xFF1E7A4B),
      ),
      OrderStatus.cancelled => (
        const Color(0xFFE5484D).withValues(alpha: .12),
        dark ? SemanticColors.danger : const Color(0xFFB3261E),
      ),
      _ => (Midnight.action.withValues(alpha: .13), Midnight.action),
    };
    return Container(
      key: Key('orders.status.${status.name}'),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        status.label,
        style: MidnightType.bodyStrong.copyWith(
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
    final title = Text(
      text,
      style: MidnightType.section.copyWith(color: Midnight.ink),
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
            decoration: BoxDecoration(border: Border.all(color: Midnight.line)),
            child: Text(
              ordersDigits('$number'),
              style: MidnightType.label.copyWith(color: Midnight.muted),
            ),
          ),
          const SizedBox(width: 8),
          title,
        ],
      ),
    );
  }
}
