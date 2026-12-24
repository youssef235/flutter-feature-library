import 'package:app_core/app_core.dart';
import 'package:material_ui/material_ui.dart';
import '../../cart_strings.dart';

/// The promo-code row in the Atelier language: an underlined field and an
/// accent "تطبيق", no box. Pure UI (rule 12).
class CouponField extends StatefulWidget {
  const CouponField({super.key, required this.onApply, this.errorText, this.s});

  final ValueChanged<String> onApply;
  final String? errorText;

  /// Null reads the app's own language.
  final CartStrings? s;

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
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.only(bottom: 6),
                  decoration: BoxDecoration(
                    border: Border(
                      bottom: BorderSide(
                        color: widget.errorText == null
                            ? Midnight.line
                            : Midnight.action,
                      ),
                    ),
                  ),
                  child: TextField(
                    key: const Key('cart.coupon.field'),
                    controller: _controller,
                    style: MidnightType.body.copyWith(color: Midnight.ink),
                    decoration: InputDecoration(
                      hintText:
                          (widget.s ?? CartStrings.forAppLanguage).couponHint,
                      hintStyle: MidnightType.body.copyWith(
                        color: Midnight.muted,
                      ),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      filled: false,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              GestureDetector(
                key: const Key('cart.coupon.apply'),
                behavior: HitTestBehavior.opaque,
                onTap: () => widget.onApply(_controller.text),
                child: Text(
                  (widget.s ?? CartStrings.forAppLanguage).apply,
                  style: MidnightType.bodyStrong.copyWith(
                    color: Midnight.action,
                  ),
                ),
              ),
            ],
          ),
          if (widget.errorText != null)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(
                widget.errorText!,
                style: MidnightType.label.copyWith(
                  color: Midnight.action,
                  fontSize: 11,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
