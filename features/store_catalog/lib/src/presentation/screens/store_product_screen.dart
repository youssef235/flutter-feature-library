import 'package:app_core/app_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/store_product.dart';
import '../cubit/store_catalog_cubit.dart';
import '../widgets/store_badge.dart';
import '../widgets/store_sign_in_prompt.dart';
import '../widgets/store_format.dart';
import '../../store_catalog_strings.dart';

/// The product page's bottom bar: 12 + 12 of padding around a 48 button.
/// The toast floats above it, so both numbers come from here and cannot
/// drift apart.
const double _buyBarButtonHeight = 48;
const double _buyBarHeight = _buyBarButtonHeight + 24;

/// The product detail in the Atelier language: a square photo, type that
/// carries the page, hairlines instead of cards, one accent on the action.
/// Size and colour chips are square, colour swatches are the only circles.
/// Pure UI (rule 12): reads the selected product from the cubit and forwards
/// every choice back to it.
class StoreProductScreen extends StatefulWidget {
  const StoreProductScreen({super.key, this.strings});

  /// Null reads the app's own language at build time.
  final StoreCatalogStrings? strings;

  @override
  State<StoreProductScreen> createState() => _StoreProductScreenState();
}

/// The swatch a colour name stands for, in either language: an English
/// catalogue's «Navy» used to fall back to the grey default while the same
/// colour written in Arabic got its own.
Color storeColorSwatch(String label) {
  if (saysWord(label, ['بنفسج', 'purple', 'violet'])) {
    return const Color(0xFF8B5CF6);
  }
  if (saysWord(label, ['أزرق', 'سماوي', 'blue', 'sky', 'azure'])) {
    return const Color(0xFF0EA5E9);
  }
  if (saysWord(label, ['أبيض', 'white'])) return const Color(0xFFE5E7EB);
  if (saysWord(label, ['أسود', 'كحلي', 'black', 'navy'])) {
    return const Color(0xFF111827);
  }
  if (saysWord(label, ['أحمر', 'وردي', 'red', 'pink', 'rose'])) {
    return const Color(0xFFF43F5E);
  }
  if (saysWord(label, ['أخضر', 'green'])) return const Color(0xFF22C55E);
  if (saysWord(label, ['بني', 'جمل', 'brown', 'tan', 'camel'])) {
    return const Color(0xFF92400E);
  }
  return const Color(0xFF64748B);
}

class _StoreProductScreenState extends State<StoreProductScreen> {
  StoreCatalogStrings get _s =>
      widget.strings ?? StoreCatalogStrings.forAppLanguage;

  String? _size;
  String? _color;
  int _quantity = 1;

  static Color _swatch(String label) => storeColorSwatch(label);

  /// The add button tells the truth: the toast waits for the answer and only
  /// says «اتضاف للسلة» when the line really landed.
  Future<void> _addToCart(StoreProduct p) async {
    final messenger = ScaffoldMessenger.of(context);
    final added = await context.read<StoreCatalogCubit>().addToCart(
      sizeLabel: _size ?? '',
      colorLabel: _color ?? '',
      quantity: _quantity,
    );
    if (!mounted || added == null) return;
    messenger.showSnackBar(
      SnackBar(
        // Above the buy bar, not under it: pinned to the bottom the sentence
        // was drawn behind the bar, so on a 390 phone the customer saw a black
        // strip and never read «اتضاف للسلة».
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, _buyBarHeight + 12),
        content: Text(added ? _s.addedToCart : _s.addToCartFailed),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ScreenRefresh(
      onRefresh: () async {
        final cubit = context.read<StoreCatalogCubit>();
        final id = cubit.state.selectedProduct?.id;
        if (id != null) await cubit.openProduct(id);
      },
      color: Midnight.action,
      backgroundColor: Midnight.surface,
      child: BlocBuilder<StoreCatalogCubit, StoreCatalogState>(
        builder: (context, state) {
          final p = state.selectedProduct;
          if (p == null) {
            return MidnightScaffold(
              tint: MidnightTint.app,
              child: Center(
                child: state.detailStatus == StoreCatalogStatus.failure
                    ? ErrorRetry(
                        message: state.errorMessage ?? _s.error,
                        onRetry: context.read<StoreCatalogCubit>().retry,
                      )
                    : const CircularProgressIndicator(),
              ),
            );
          }
          _size ??= p.sizes.firstOrNull;
          _color ??= p.colors.firstOrNull;
          return MidnightScaffold(
            tint: MidnightTint.app,
            bottom: _BuyBar(
              s: _s,
              productName: p.name,
              quantity: _quantity,
              total: formatPrice(p.price * _quantity),
              onMinus: _quantity > 1 ? () => setState(() => _quantity--) : null,
              onPlus: () => setState(() => _quantity++),
              onAdd: () => _addToCart(p),
            ),
            child: Column(
              children: [
                _Bar(
                  s: _s,
                  cartRoute: context.read<StoreCatalogCubit>().cartRoute,
                  cartCount: context.read<StoreCatalogCubit>().cartCount,
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, box) {
                      final wide = box.maxWidth >= 980;
                      final main = _mainColumn(context, state, p, wide);
                      if (!wide) {
                        return Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 640),
                            child: ListView(
                              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                              children: main,
                            ),
                          ),
                        );
                      }
                      return Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 1120),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: ListView(
                                  padding: const EdgeInsets.fromLTRB(
                                    20,
                                    0,
                                    8,
                                    20,
                                  ),
                                  children: main,
                                ),
                              ),
                              const SizedBox(width: 16),
                              SizedBox(
                                width: 320,
                                child: ListView(
                                  padding: const EdgeInsets.fromLTRB(
                                    0,
                                    0,
                                    8,
                                    20,
                                  ),
                                  children: _sideColumn(
                                    context,
                                    state,
                                    p,
                                    s: _s,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _mainColumn(
    BuildContext context,
    StoreCatalogState state,
    StoreProduct p,
    bool wide,
  ) {
    final favourite = state.favoriteIds.contains(p.id);
    // The department's glyph, for a product that ships without a picture: the
    // page should say what kind of thing this is, not show the generic "no
    // image" mark next to cards that already carry their category icon.
    String? categoryIcon;
    for (final c in state.home?.categories ?? const <StoreCategory>[]) {
      if (c.id == p.categoryId) {
        categoryIcon = c.iconKey;
        break;
      }
    }
    return [
      Stack(
        children: [
          // The photo slot: a real photo covers this box edge to edge, so the
          // empty state keeps exactly its landscape shape rather than growing
          // taller than a photo ever would. Its mark is sized from the slot,
          // so a photo-less product reads as a drawn card and not as a large
          // grey rectangle with a speck in the middle. The tint is the
          // template's accent, so an empty tile still belongs to the palette.
          Builder(
            builder: (context) {
              final slot = wide ? 360.0 : 280.0;
              return Container(
                height: slot,
                decoration: BoxDecoration(
                  color: Midnight.action.withValues(alpha: 0.06),
                ),
                clipBehavior: Clip.hardEdge,
                child: ContentImage(
                  imageUrl: p.imageUrl,
                  iconKey: p.iconKey,
                  categoryIconKey: categoryIcon,
                  color: Midnight.action,
                  iconSize: slot * 0.44,
                ),
              );
            },
          ),
          PositionedDirectional(
            top: 12,
            end: 12,
            // A reader had nothing here: the heart is a bare icon in a
            // gesture, so the product page could not be favourited at all
            // without sight.
            child: Semantics(
              // `container` keeps this node its own: without it the web
              // engine merged the switch into the photo slot and reported a
              // 756x360 focus area over the picture instead of the 40x40 box.
              container: true,
              button: true,
              toggled: favourite,
              // A stable name with the state carried by toggled: action wording
              // made it read as «add to favourites, switch, off» - the action
              // twice and the state not at all. The product's name belongs in
              // it: measured live, the page's switch read «المفضلة» alone while
              // every card's heart said which product it belonged to.
              label: _s.inFavorites(p.name),
              child: GestureDetector(
                key: const Key('store_product.heart'),
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  final cubit = context.read<StoreCatalogCubit>();
                  if (!cubit.toggleFavorite(p)) {
                    showFavoriteSignInPrompt(
                      context,
                      signInRoute: cubit.signInRoute,
                    );
                  }
                },
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Midnight.bg.withValues(alpha: 0.92),
                    border: Border.all(color: Midnight.line),
                  ),
                  child: Icon(
                    favourite ? Icons.favorite : Icons.favorite_border,
                    size: 18,
                    color: favourite ? Midnight.action : Midnight.ink,
                  ),
                ),
              ),
            ),
          ),
          if (p.discountPercent != null)
            PositionedDirectional(
              top: 12,
              start: 12,
              child: StoreBadge(
                isNew: false,
                discountPercent: p.discountPercent,
              ),
            ),
        ],
      ),
      const SizedBox(height: 18),
      if (p.brand.isNotEmpty) ...[
        Text(
          p.brand,
          style: MidnightType.micro.copyWith(color: Midnight.muted),
        ),
        const SizedBox(height: 6),
      ],
      Text(
        AppMoney.serverText(p.name),
        style: MidnightType.brand.copyWith(
          fontSize: wide ? 26 : 20,
          color: Midnight.ink,
        ),
      ),
      const SizedBox(height: 10),
      _RatingLine(product: p, s: _s),
      const SizedBox(height: 14),
      Row(
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(
            formatPrice(p.price),
            key: const Key('product.price'),
            style: MidnightType.brand.copyWith(
              fontSize: wide ? 24 : 19,
              color: Midnight.ink,
            ),
          ),
          if (p.oldPrice != null) ...[
            const SizedBox(width: 10),
            Text(
              formatPrice(p.oldPrice!),
              key: const Key('product.old-price'),
              style: MidnightType.label.copyWith(
                color: Midnight.muted,
                decoration: TextDecoration.lineThrough,
                decorationColor: Midnight.muted,
              ),
            ),
          ],
          if (p.oldPrice != null && p.oldPrice! > p.price) ...[
            const SizedBox(width: 10),
            Text(
              _s.savePercent(
                arabicDigits(
                  '${p.discountPercent ?? (100 - (p.price / p.oldPrice!) * 100).round()}',
                ),
              ),
              key: const Key('product.discount'),
              style: MidnightType.label.copyWith(color: Midnight.action),
            ),
          ],
        ],
      ),
      if (p.sizes.isNotEmpty) ...[
        const SizedBox(height: 20),
        Divider(height: 1, thickness: 1, color: Midnight.line),
        const SizedBox(height: 14),
        Text(
          _s.sizePicker,
          style: MidnightType.bodyStrong.copyWith(color: Midnight.ink),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in p.sizes)
              GestureDetector(
                onTap: () => setState(() => _size = s),
                child: Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: _size == s ? Midnight.action : Midnight.line,
                      width: _size == s ? 1.5 : 1,
                    ),
                  ),
                  child: Text(
                    AppMoney.normalizeDigits(s),
                    style: MidnightType.body.copyWith(
                      color: _size == s ? Midnight.action : Midnight.ink,
                      fontWeight: _size == s
                          ? FontWeight.w600
                          : FontWeight.w500,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
      if (p.colors.isNotEmpty) ...[
        const SizedBox(height: 20),
        Divider(height: 1, thickness: 1, color: Midnight.line),
        const SizedBox(height: 14),
        Row(
          children: [
            Text(
              _s.color,
              style: MidnightType.bodyStrong.copyWith(color: Midnight.ink),
            ),
            if ((_color ?? '').isNotEmpty) ...[
              const SizedBox(width: 8),
              Text(
                _color!,
                style: MidnightType.label.copyWith(color: Midnight.muted),
              ),
            ],
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final c in p.colors)
              Semantics(
                // Own node, own rect: merged, the row reported one full-width
                // strip instead of a swatch-sized target per colour.
                container: true,
                button: true,
                selected: _color == c,
                label: _s.colorOption(c),
                excludeSemantics: true,
                child: GestureDetector(
                  onTap: () => setState(() => _color = c),
                  child: Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: _color == c ? Midnight.action : Midnight.line,
                      ),
                    ),
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: _swatch(c),
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
      const SizedBox(height: 20),
      Divider(height: 1, thickness: 1, color: Midnight.line),
      const SizedBox(height: 14),
      Text(
        _s.description,
        style: MidnightType.bodyStrong.copyWith(color: Midnight.ink),
      ),
      const SizedBox(height: 8),
      Text(
        AppMoney.serverText(p.description),
        style: MidnightType.body.copyWith(color: Midnight.label, height: 1.9),
      ),
    ];
  }
}

/// The product app bar: the title in the text face, a plain cart glyph, and
/// the hairline rule that separates it from the page.
class _Bar extends StatelessWidget {
  const _Bar({this.cartRoute, this.cartCount, this.s});

  /// Null reads the app's own language.
  final StoreCatalogStrings? s;

  final String? cartRoute;
  final ValueListenable<int>? cartCount;

  @override
  Widget build(BuildContext context) {
    final t = s ?? StoreCatalogStrings.forAppLanguage;
    return Container(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Midnight.line)),
      ),
      padding: const EdgeInsets.fromLTRB(20, 6, 8, 6),
      child: Row(
        children: [
          Semantics(
            button: true,
            label: t.back,
            excludeSemantics: true,
            onTap: () => Navigator.of(context).maybePop(),
            child: GestureDetector(
              key: const Key('store_product.back'),
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).maybePop(),
              child: Container(
                width: 34,
                height: 34,
                margin: const EdgeInsets.symmetric(vertical: 5),
                decoration: BoxDecoration(
                  border: Border.all(color: Midnight.line),
                ),
                child: Icon(Icons.chevron_right, size: 18, color: Midnight.ink),
              ),
            ),
          ),
          Expanded(
            child: Text(
              t.productDetails,
              style: MidnightType.section.copyWith(color: Midnight.ink),
            ),
          ),
          // Same rule as the home's bag: no route on screen, no button.
          if (cartRoute != null && AvailableRoutes.has(context, cartRoute!))
            Semantics(
              button: true,
              label: t.cart,
              excludeSemantics: true,
              onTap: () => Navigator.of(context).pushNamed(cartRoute!),
              child: GestureDetector(
                key: const Key('store_product.cart'),
                behavior: HitTestBehavior.opaque,
                onTap: () => Navigator.of(context).pushNamed(cartRoute!),
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: ValueListenableBuilder<int>(
                    valueListenable: cartCount ?? ValueNotifier<int>(0),
                    builder: (context, count, child) => Stack(
                      clipBehavior: Clip.none,
                      alignment: Alignment.center,
                      children: [
                        Icon(
                          Icons.shopping_cart_outlined,
                          size: 20,
                          color: Midnight.ink,
                        ),
                        if (count > 0)
                          PositionedDirectional(
                            top: -1,
                            end: -1,
                            child: Container(
                              key: const Key('store_product.cart_badge'),
                              constraints: const BoxConstraints(minWidth: 16),
                              height: 16,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: Midnight.ink,
                                borderRadius: BorderRadius.circular(
                                  MidnightAppRadius.pill,
                                ),
                              ),
                              child: Text(
                                arabicDigits('$count'),
                                style: MidnightType.badge.copyWith(
                                  height: 1,
                                  color: Midnight.bg,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// The pinned buy bar: a square stepper on one side, one accent action on the
/// other.
class _BuyBar extends StatelessWidget {
  const _BuyBar({
    required this.productName,
    required this.quantity,
    required this.total,
    required this.onMinus,
    required this.onPlus,
    required this.onAdd,
    this.s,
  });

  /// Null reads the app's own language.
  final StoreCatalogStrings? s;

  /// The product's name, so the bar's add button says what it adds: measured
  /// live, it read «أضف للسلة — ٢٬٨٩٩ ج.م» with no product in it.
  final String productName;
  final int quantity;
  final String total;
  final VoidCallback? onMinus;
  final VoidCallback onPlus;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final t = s ?? StoreCatalogStrings.forAppLanguage;
    final side = AppFrameInsets.of(context, maxWidth: 1120);
    return Container(
      padding: EdgeInsets.fromLTRB(side, 12, side, 12),
      decoration: BoxDecoration(
        color: Midnight.bg,
        border: Border(top: BorderSide(color: Midnight.line)),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: Midnight.line),
                ),
                child: Row(
                  textDirection: TextDirection.ltr,
                  children: [
                    _Step(Icons.remove, onMinus, label: t.fewer),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Text(
                        arabicDigits('$quantity'),
                        style: MidnightType.bodyStrong.copyWith(
                          color: Midnight.ink,
                        ),
                      ),
                    ),
                    _Step(Icons.add, onPlus, label: t.more),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Material(
                      color: Midnight.action,
                      borderRadius: BorderRadius.circular(2),
                      child: InkWell(
                        // Keyed so a walk can put the product in the cart
                        // without guessing which «أضف للسلة» it found.
                        key: const Key('store_product.add'),
                        borderRadius: BorderRadius.circular(2),
                        onTap: onAdd,
                        child: SizedBox(
                          height: _buyBarButtonHeight,
                          child: Center(
                            child: Semantics(
                              label: t.addToCartTotal(productName, total),
                              child: ExcludeSemantics(
                                child: Text(
                                  t.addToCartTotalPlain(total),
                                  style: MidnightType.bodyStrong.copyWith(
                                    color: Midnight.bg,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The second column a wide screen gets beside the product: shipping and
/// returns, the specs a shopper asks about, and a few other products. All
/// three are hairline sections, not cards.
List<Widget> _sideColumn(
  BuildContext context,
  StoreCatalogState state,
  StoreProduct p, {
  StoreCatalogStrings? s,
}) {
  final t = s ?? StoreCatalogStrings.forAppLanguage;
  final related = <StoreProduct>[];
  void add(Iterable<StoreProduct> items) {
    for (final x in items) {
      if (related.length >= 3) return;
      if (x.id == p.id) continue;
      if (related.any((r) => r.id == x.id)) continue;
      related.add(x);
    }
  }

  add(state.listingProducts);
  final home = state.home;
  if (home != null) {
    add(home.flashProducts);
    add(home.newProducts);
  }

  return [
    _SideSection(
      title: t.shippingTitle,
      rows: [
        (Icons.schedule, t.shippingDelivery),
        (Icons.payments_outlined, t.cashOnDelivery),
        (Icons.assignment_return_outlined, t.freeReturns),
        (Icons.verified_outlined, t.warranty),
      ],
    ),
    const SizedBox(height: 18),
    _SideSection(
      title: t.specsTitle,
      rows: [
        (Icons.sell_outlined, t.brand(p.brand.isEmpty ? '—' : p.brand)),
        if (p.sizes.isNotEmpty)
          (
            Icons.straighten,
            t.sizesAvailable(arabicDigits('${p.sizes.length}')),
          ),
        if (p.colors.isNotEmpty)
          (
            Icons.palette_outlined,
            t.colorsAvailable(arabicDigits('${p.colors.length}')),
          ),
        if (p.soldCount > 0)
          (
            Icons.local_fire_department_outlined,
            t.soldTimes(arabicDigits('${p.soldCount}')),
          ),
      ],
    ),
    if (related.isNotEmpty) ...[
      const SizedBox(height: 18),
      Divider(height: 1, thickness: 1, color: Midnight.line),
      const SizedBox(height: 14),
      Text(
        t.similarProducts,
        style: MidnightType.bodyStrong.copyWith(color: Midnight.ink),
      ),
      const SizedBox(height: 10),
      for (final r in related)
        GestureDetector(
          key: Key('store_product.related.${r.id}'),
          behavior: HitTestBehavior.opaque,
          onTap: () => context.read<StoreCatalogCubit>().openProduct(r.id),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                SizedBox(
                  width: 44,
                  height: 44,
                  child: ContentImage(
                    imageUrl: r.imageUrl,
                    iconKey: r.iconKey,
                    color: Midnight.muted,
                    iconSize: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppMoney.serverText(r.name),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: MidnightType.body.copyWith(color: Midnight.ink),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        formatPrice(r.price),
                        style: MidnightType.label.copyWith(color: Midnight.ink),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
    ],
  ];
}

/// One titled hairline section of labelled rows in the product's second column.
class _SideSection extends StatelessWidget {
  const _SideSection({required this.title, required this.rows});

  final String title;
  final List<(IconData, String)> rows;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Divider(height: 1, thickness: 1, color: Midnight.line),
        const SizedBox(height: 14),
        Text(
          title,
          style: MidnightType.bodyStrong.copyWith(color: Midnight.ink),
        ),
        const SizedBox(height: 10),
        for (final row in rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(row.$1, size: 14, color: Midnight.muted),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    row.$2,
                    style: MidnightType.label.copyWith(
                      color: Midnight.label,
                      height: 1.6,
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Step extends StatelessWidget {
  const _Step(this.icon, this.onTap, {required this.label});

  final IconData icon;
  final VoidCallback? onTap;

  /// What the step says it does: the two steps are bare icons otherwise, so a
  /// reader heard nothing for them (the disabled one was not in the tree at
  /// all).
  final String label;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    enabled: onTap != null,
    label: label,
    excludeSemantics: true,
    child: GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 36,
        height: 36,
        child: Icon(
          icon,
          size: 16,
          color: onTap == null ? Midnight.line : Midnight.ink,
        ),
      ),
    ),
  );
}

/// The rating line above the price. Tappable when the catalog has a reviews
/// route, so the count a customer reads is the way to the reviews; plain text
/// when reviews are off.
class _RatingLine extends StatelessWidget {
  const _RatingLine({required this.product, this.s});

  /// Null reads the app's own language.
  final StoreCatalogStrings? s;

  final StoreProduct product;

  @override
  Widget build(BuildContext context) {
    final t = s ?? StoreCatalogStrings.forAppLanguage;
    final cubit = context.read<StoreCatalogCubit>();
    final route = cubit.reviewsRoute;
    final line = Row(
      children: [
        Icon(Icons.star_rounded, size: 13, color: Midnight.muted),
        Text(
          ' ${arabicDigits(product.rating.toStringAsFixed(1)).replaceAll('.', t.decimalSeparator)} '
          '${t.ratingCount(formatCount(product.ratingCount))}',
          style: MidnightType.label.copyWith(color: Midnight.muted),
        ),
        const SizedBox(width: 10),
        Text(
          t.soldPlus(formatCount(product.soldCount)),
          style: MidnightType.label.copyWith(color: Midnight.muted),
        ),
      ],
    );
    if (route == null) return line;
    return Semantics(
      button: true,
      label: t.reviews,
      child: InkWell(
        onTap: () {
          cubit.reviewsLoader?.call(product.id);
          Navigator.of(context).pushNamed(route);
        },
        child: line,
      ),
    );
  }
}
