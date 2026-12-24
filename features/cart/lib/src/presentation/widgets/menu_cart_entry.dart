import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../cubit/cart_cubit.dart';
import '../cubit/cart_state.dart';
import 'cart_format.dart';
import '../../cart_strings.dart';

/// The restaurant menu's two cart entry points, drawn by the cart feature so
/// every host draws the same ones: the pinned bar over the menu and the
/// header button with its live count.
///
/// The catalog feature owns the two slots (`cartBarBuilder`,
/// `headerActionBuilder`) and never imports the cart; the host supplies the
/// cubit and how to open the cart screen (rule 11). Both hosts use these:
/// the platform app (`lib/main.dart`) and the generated app
/// (`lib/host/generated_app.dart`). When only the platform set them, a
/// generated restaurant app shipped a cart screen with nothing that opened
/// it: no bar, no header button and no row in «المزيد».
class MenuCartIcon extends StatelessWidget {
  const MenuCartIcon({
    super.key,
    required this.cubit,
    required this.onOpen,
    this.s,
  });

  final CartCubit? cubit;
  final VoidCallback onOpen;

  /// Null reads the app's own language.
  final CartStrings? s;

  @override
  Widget build(BuildContext context) {
    final c = cubit;
    if (c == null) return const SizedBox.shrink();
    return BlocBuilder<CartCubit, CartState>(
      bloc: c,
      builder: (context, state) {
        final count = state.cart.entries.fold<int>(
          0,
          (sum, e) => sum + e.quantity,
        );
        // Measured on the live restaurant template: the header's only cart
        // control reached the tree as a bare «button», so a reader had no way
        // to know it opens the cart (or how many items are in it).
        return Semantics(
          button: true,
          label: count > 0
              ? (s ?? CartStrings.forAppLanguage).cartLabel(
                  cartDigits('$count'),
                  count,
                )
              : (s ?? CartStrings.forAppLanguage).cartLabelEmpty,
          onTap: onOpen,
          excludeSemantics: true,
          child: GestureDetector(
            key: const Key('menu.cart'),
            behavior: HitTestBehavior.opaque,
            onTap: onOpen,
            child: SizedBox(
              width: 40,
              height: 40,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Midnight.brandInk.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(
                        MidnightAppRadius.x10,
                      ),
                    ),
                    child: Center(
                      child: AppIcon(
                        'ui_bag',
                        size: 20,
                        color: Midnight.brandInk,
                      ),
                    ),
                  ),
                  if (count > 0)
                    PositionedDirectional(
                      top: -4,
                      start: -4,
                      child: Container(
                        key: const Key('menu.cart.count'),
                        constraints: const BoxConstraints(minWidth: 18),
                        height: 18,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Midnight.brandInk,
                          borderRadius: BorderRadius.circular(
                            MidnightAppRadius.pill,
                          ),
                        ),
                        child: Text(
                          cartDigits('$count'),
                          style: TextStyle(
                            color: Midnight.brand,
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                            height: 1,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// The pinned "عرض السلة" bar under the menu. Hidden while the cart is empty,
/// so an empty cart never takes space from the menu.
class MenuCartBar extends StatelessWidget {
  const MenuCartBar({
    super.key,
    required this.cubit,
    required this.onOpen,
    this.s,
  });

  final CartCubit? cubit;
  final VoidCallback onOpen;

  /// Null reads the app's own language.
  final CartStrings? s;

  @override
  Widget build(BuildContext context) {
    final c = cubit;
    if (c == null) return const SizedBox.shrink();
    return BlocBuilder<CartCubit, CartState>(
      bloc: c,
      builder: (context, state) {
        final count = state.cart.entries.fold<int>(
          0,
          (sum, e) => sum + e.quantity,
        );
        if (count == 0) return const SizedBox.shrink();
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: GestureDetector(
              onTap: onOpen,
              child: Container(
                height: 54,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                  color: MidnightTint.amber.acc,
                  borderRadius: BorderRadius.circular(18),
                ),
                // The label gives way to the price: English says the same
                // thing in more letters than Arabic, and a fixed row let the
                // two run off the bar.
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        (s ?? CartStrings.forAppLanguage).viewCart(
                          cartDigits('$count'),
                          count,
                        ),
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: MidnightTint.amber.ink,
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    Text(
                      '${cartDigits('${state.cart.total.round()}')} '
                      '${(s ?? CartStrings.forAppLanguage).currencySuffix}',
                      style: TextStyle(
                        color: MidnightTint.amber.ink,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
