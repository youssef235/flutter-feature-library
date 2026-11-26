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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              key: const Key('cart.coupon.field'),
              controller: _controller,
              decoration: InputDecoration(
                hintText: 'عندك كود خصم؟',
                errorText: widget.errorText,
              ),
            ),
          ),
          const SizedBox(width: 8),
          TextButton(
            key: const Key('cart.coupon.apply'),
            onPressed: () => widget.onApply(_controller.text),
            child: const Text('تطبيق'),
          ),
        ],
      ),
    );
  }
}
