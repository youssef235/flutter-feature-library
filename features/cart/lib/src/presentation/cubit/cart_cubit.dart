import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../cart_config.dart';
import '../../cart_events.dart';
import '../../domain/entities/cart.dart';
import '../../domain/repositories/cart_repository.dart';
import 'cart_state.dart';

/// The cart: merges dishes the host forwards through [addDish] (the
/// catalog emits `DishAddedToCart`; the host maps it onto the cart's
/// incoming contract so the cart never imports the catalog), edits
/// quantities, applies coupons, and emits [CheckoutRequested]. Per-user
/// persistence goes through [CartRepository]; every mutation is saved.
final class CartCubit extends Cubit<CartState> {
  CartCubit({
    required CartRepository repository,
    required EventBus eventBus,
    this.config = const CartConfig(),
  }) : _repository = repository,
       _eventBus = eventBus,
       super(const CartState());

  final CartRepository _repository;
  final EventBus _eventBus;
  final CartConfig config;
  String? _userId;

  /// Loads the signed-in user's cart. Safe to call again on user switch.
  Future<void> loadFor(String userId) async {
    _userId = userId;
    emit(state.copyWith(status: CartStatus.loading));
    try {
      final result = await _repository.cartOf(userId);
      emit(
        state.copyWith(
          status: CartStatus.ready,
          cart: Cart(
            entries: result.entries,
            coupon: result.coupon,
            deliveryFee: config.deliveryFee,
            serviceFee: config.serviceFee,
          ),
        ),
      );
    } on CartException catch (e) {
      emit(state.copyWith(status: CartStatus.failure, errorMessage: e.message));
    }
  }

  /// Incoming contract: the host calls this when another feature (the
  /// catalog) reports a customized dish. [unitPrice] is the customized
  /// price of one dish before quantity.
  Future<void> addDish({
    required String itemId,
    required String itemName,
    String? sizeLabel,
    List<String> extraLabels = const [],
    required int quantity,
    required double unitPrice,
  }) async {
    final incoming = CartEntry(
      itemId: itemId,
      itemName: itemName,
      sizeLabel: sizeLabel,
      extraLabels: extraLabels,
      quantity: quantity,
      unitPrice: unitPrice,
    );
    final entries = List<CartEntry>.of(state.cart.entries);
    final index = entries.indexWhere(
      (entry) => entry.sameCustomization(incoming),
    );
    if (index >= 0) {
      entries[index] = entries[index].withQuantity(
        entries[index].quantity + incoming.quantity,
      );
    } else {
      entries.add(incoming);
    }
    await _persist(entries, state.cart.coupon);
  }

  Future<void> setQuantity(int index, int quantity) async {
    final entries = List<CartEntry>.of(state.cart.entries);
    if (index < 0 || index >= entries.length) return;
    entries[index] = entries[index].withQuantity(quantity);
    await _persist(entries, state.cart.coupon);
  }

  Future<void> removeAt(int index) async {
    final entries = List<CartEntry>.of(state.cart.entries)..removeAt(index);
    await _persist(entries, state.cart.coupon);
  }

  Future<void> clearAll() async {
    final userId = _userId;
    if (userId != null) await _repository.clear(userId);
    emit(
      state.copyWith(
        cart: Cart(
          deliveryFee: config.deliveryFee,
          serviceFee: config.serviceFee,
        ),
        couponError: () => null,
      ),
    );
  }

  /// Validates and applies a promo code; failures land in
  /// [CartState.couponError] for the field to show.
  Future<void> applyCoupon(String code) async {
    final userId = _userId;
    if (userId == null) return;
    try {
      final coupon = await _repository.validateCoupon(userId, code);
      await _persist(state.cart.entries, coupon);
      emit(state.copyWith(couponError: () => null));
    } on CartException catch (e) {
      emit(state.copyWith(couponError: () => e.message));
    }
  }

  /// Confirms the order intent; checkout (a later batch) picks the event
  /// up. The cart stays intact until an order actually succeeds.
  void checkout() {
    if (state.cart.isEmpty) return;
    _eventBus.emit(
      CheckoutRequested(
        entriesCount: state.cart.entries.length,
        total: state.cart.total,
      ),
    );
  }

  Future<void> _persist(List<CartEntry> entries, Coupon? coupon) async {
    final cart = Cart(
      entries: List.unmodifiable(entries),
      coupon: coupon,
      deliveryFee: config.deliveryFee,
      serviceFee: config.serviceFee,
    );
    emit(state.copyWith(cart: cart));
    final userId = _userId;
    if (userId != null) await _repository.save(userId, entries, coupon);
  }
}
