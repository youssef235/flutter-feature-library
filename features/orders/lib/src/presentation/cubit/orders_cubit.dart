import '../../orders_strings.dart';
import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/checkout.dart';
import '../../domain/entities/order.dart';
import '../../domain/repositories/orders_repository.dart';
import '../../orders_events.dart';
import 'orders_state.dart';

/// Checkout + order history: the host starts a checkout by forwarding
/// the cart's snapshot through [beginCheckout] (the orders feature never
/// imports the cart), the user picks speed and notes, and [confirm]
/// places the order and emits [OrderPlaced] for the host to clear the
/// cart and navigate.
final class OrdersCubit extends Cubit<OrdersState> {
  OrdersCubit({
    required OrdersRepository repository,
    required EventBus eventBus,
  }) : _repository = repository,
       _eventBus = eventBus,
       super(const OrdersState());

  final OrdersRepository _repository;
  final EventBus _eventBus;
  String? _userId;

  /// The user the history was last loaded for; null before sign-in.
  String? get userId => _userId;
  String? _deliveryAddress;

  /// Loads the signed-in user's order history.
  Future<void> loadFor(String userId) async {
    _userId = userId;
    emit(state.copyWith(status: OrdersStatus.loading));
    try {
      final orders = await _repository.myOrders(userId);
      emit(state.copyWith(status: OrdersStatus.ready, orders: orders));
    } on OrdersException catch (e) {
      emit(
        state.copyWith(status: OrdersStatus.failure, errorMessage: e.message),
      );
    } catch (_) {
      // Anything else (a payload that does not parse) still ends the load:
      // a screen must never spin forever.
      emit(
        state.copyWith(
          status: OrdersStatus.failure,
          errorMessage: OrdersStrings.forAppLanguage.errorLoad,
        ),
      );
    }
  }

  /// Selects the order the detail and tracking screens render.
  void selectOrder(Order order) {
    emit(state.copyWith(selected: () => order));
  }

  /// Incoming contract: opens checkout for the forwarded cart snapshot.
  void beginCheckout(CheckoutCart cart) {
    emit(
      state.copyWith(
        status: OrdersStatus.ready,
        draft: () => CheckoutDraft(cart: cart, addressLabel: _deliveryAddress),
      ),
    );
  }

  /// Incoming contract: the user's current delivery address (null when they
  /// have none). Applies to the open checkout too.
  void setDeliveryAddress(String? label) {
    _deliveryAddress = label;
    final draft = state.draft;
    if (draft == null) return;
    emit(
      state.copyWith(
        draft: () => CheckoutDraft(
          cart: draft.cart,
          speed: draft.speed,
          paymentLabel: draft.paymentLabel,
          addressLabel: label,
          notes: draft.notes,
        ),
      ),
    );
  }

  void selectSpeed(DeliverySpeed speed) {
    final draft = state.draft;
    if (draft == null) return;
    emit(state.copyWith(draft: () => draft.copyWith(speed: speed)));
  }

  void setNotes(String notes) {
    final draft = state.draft;
    if (draft == null) return;
    emit(state.copyWith(draft: () => draft.copyWith(notes: notes)));
  }

  /// Places the order. On success: the order lands in history, the
  /// confirmation data is set, and [OrderPlaced] goes out for the host.
  Future<void> confirm() async {
    final draft = state.draft;
    final userId = _userId;
    if (draft == null || userId == null || !draft.canConfirm) return;
    emit(state.copyWith(status: OrdersStatus.placing));
    try {
      final order = await _repository.place(
        userId: userId,
        restaurantName: draft.cart.restaurantName,
        lines: draft.cart.lines,
        discount: draft.cart.discount,
        deliveryFee: draft.deliveryFee,
        serviceFee: draft.cart.serviceFee,
        couponCode: draft.cart.couponCode,
        paymentLabel: draft.paymentLabel,
        // Pickup has no delivery address; the receipt says so instead of
        // the app failing on a null address.
        addressLabel: draft.addressLabel ?? DeliverySpeed.pickup.label,
        notes: draft.notes.isEmpty ? null : draft.notes,
      );
      emit(
        state.copyWith(
          status: OrdersStatus.placed,
          draft: () => null,
          lastPlaced: order,
          orders: [order, ...state.orders],
        ),
      );
      _eventBus.emit(OrderPlaced(order: order));
    } on OrdersException catch (e) {
      emit(
        state.copyWith(status: OrdersStatus.failure, errorMessage: e.message),
      );
    } catch (_) {
      emit(
        state.copyWith(
          status: OrdersStatus.failure,
          errorMessage: OrdersStrings.forAppLanguage.errorConfirm,
        ),
      );
    }
  }
}
