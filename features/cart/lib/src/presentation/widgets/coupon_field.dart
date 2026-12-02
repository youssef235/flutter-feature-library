import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';

/// The promo-code row (design r5): field + تطبيق. Pure UI (rule 12).
class CouponField extends StatefulWidget {
  const CouponField({super.key, required this.onApply, this.errorText});

  final ValueChanged<String> onApply;
  final String? errorText;

  @override
  State<CouponField> createState() => _CouponFieldState();
}

class _CouponFieldState extends State<CouponField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tint = MidnightTint.amber;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
            decoration: BoxDecoration(
              color: Midnight.glass,
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: MidnightTint.amber.acc.withValues(alpha: 0.267),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.card_giftcard_outlined, size: 17, color: tint.acc),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    key: const Key('cart.coupon.field'),
                    controller: _controller,
                    style: TextStyle(fontSize: 12, color: Midnight.ink),
                    decoration: InputDecoration(
                      hintText: 'عندك كود خصم؟',
                      hintStyle: TextStyle(fontSize: 12, color: Midnight.muted),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      isDense: true,
                    ),
                  ),
                ),
                GestureDetector(
                  key: const Key('cart.coupon.apply'),
                  onTap: () => widget.onApply(_controller.text),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      gradient: tint.gradient,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Text(
                      'تطبيق',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                        color: tint.ink,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (widget.errorText != null)
            Padding(
              padding: const EdgeInsets.only(top: 6, right: 4),
              child: Text(
                widget.errorText!,
                style: const TextStyle(
                  fontSize: 10.5,
                  color: SemanticColors.danger,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
