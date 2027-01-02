import 'package:app_core/app_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/store_cart.dart';
import '../../domain/repositories/store_cart_repository.dart';
import '../../store_cart_events.dart';
import '../../store_cart_strings.dart';

part 'store_cart_state.dart';

/// The one courier every order ships with: the customer no longer picks a
/// company. Flip this line to change it for every order.
const ShippingMethod kStoreShippingMethod = ShippingMethod.delivery;

/// Coordinates the store cart and checkout (designs s6-s7). Pure UI +
/// events (rule 12): catalog add-to-cart arrives as parameters via the
/// host (which listens to StoreProductAddedToCart), and a placed order
/// goes out as StoreOrderPlaced. This cubit never imports the catalog
/// or orders features.
final class StoreCartCubit extends Cubit<StoreCartState> {
  StoreCartCubit({
    required StoreCartRepository repository,
    required EventBus eventBus,
    this.loadPaymentMethods,
    this.userIdProvider,
  }) : _repository = repository,
       _eventBus = eventBus,
       super(const StoreCartState());

  /// Asks the host for the user's real payment methods. The cart never
  /// invents one: an empty answer keeps cash on delivery.
  final Future<List<String>> Function()? loadPaymentMethods;

  /// Set by the host: the signed-in user's id, read when an add arrives
  /// before the cart screen ever opened. Without it the cart dropped that
  /// first «أضف للسلة» and then showed an empty cart.
  final String? Function()? userIdProvider;

  final StoreCartRepository _repository;
  final EventBus _eventBus;

  ShippingMethod get _shipping =>
      state.cart?.shippingMethod ?? kStoreShippingMethod;

  /// The customer's words for a failure. The repository carries a code and
  /// a developer-facing message; the screen draws the sentence the app's own
  /// language asks for, so an English app never reads Arabic.
  String _failure(StoreCartException e) {
    // Arabic keeps the repository's own words, letter for letter: an app the
    // owner already ships must not change. An English app gets the sentence
    // the code names, because the repository's is Arabic.
    if (AppMoney.language.isArabic) return e.message;
    final s = StoreCartStrings.forAppLanguage;
    return switch (e.code) {
      'coupon_not_found' => s.couponNotFound,
      // product_not_found, entry_not_found, not_found: one sentence.
      final code when code.endsWith('not_found') => s.notFound,
      _ => e.message,
    };
  }

  Future<void> Function()? _retryLoad;

  /// Re-runs the last load that was started; the screen's retry button.
  Future<void> retry() async => _retryLoad?.call();

  /// Entry point for hosts on sign-in: loads the user's cart.
  Future<void> loadFor(String userId) async {
    _retryLoad = () => loadFor(userId);
    emit(
      state.copyWith(
        status: StoreCartStatus.loading,
        userId: userId,
        lastOrder: () => null,
      ),
    );
    await _refresh(userId);
    await _loadCities();
    await _loadAddresses();
    await _loadPaymentMethods();
  }

  Future<void> _loadPaymentMethods() async {
    final load = loadPaymentMethods;
    if (load == null) return;
    List<String> methods;
    try {
      methods = await load();
    } catch (_) {
      // A server that cannot answer leaves the cash-on-delivery default.
      return;
    }
    if (isClosed) return;
    emit(
      state.copyWith(
        paymentMethods: methods,
        paymentLabel: methods.isEmpty || methods.contains(state.paymentLabel)
            ? null
            : methods.first,
      ),
    );
  }

  /// The cities the app delivers to. A server that cannot answer leaves the
  /// list empty and the checkout says the delivery has no city yet, instead of
  /// inventing one.
  Future<void> _loadCities() async {
    List<StoreShippingCity> cities;
    try {
      cities = await _repository.cities();
    } catch (_) {
      return;
    }
    if (isClosed) return;
    final selected = state.selectedCity;
    final stillThere = selected == null
        ? null
        : cities.where((c) => c.id == selected.id).firstOrNull;
    emit(state.copyWith(cities: cities, selectedCity: () => stillThere));
    // An owner who added no delivery city leaves the customer no delivery to
    // choose. The order is collected from the branch instead of dead-ending
    // on a city list that has nothing in it.
    if (cities.isEmpty && _shipping == ShippingMethod.delivery) {
      await selectShipping(ShippingMethod.pickup);
    }
  }

  /// The addresses the server already holds. A failure leaves the list empty:
  /// the customer can still type a new one.
  Future<void> _loadAddresses() async {
    final userId = state.userId;
    if (userId == null) return;
    List<StoreAddress> saved;
    try {
      saved = await _repository.addresses(userId);
    } catch (_) {
      return;
    }
    if (isClosed) return;
    // A customer who already saved an address does not type it again: the
    // order ships to it unless he picks another one, and its city is the
    // shipping city the total is computed on.
    final first = saved.isEmpty ? null : saved.first;
    final city = first == null || first.cityId.isEmpty
        ? null
        : state.cities.where((c) => c.id == first.cityId).firstOrNull;
    final typed = state.addressLabel.trim().isNotEmpty;
    emit(
      state.copyWith(
        addresses: saved,
        addressLabel: typed || first == null ? null : first.details,
        selectedCity: () => state.selectedCity ?? city,
      ),
    );
  }

  /// Saves the address the customer typed, with the city it belongs to, and
  /// makes it the one this order ships to.
  Future<void> saveAddress(String details, {String phone = ''}) async {
    final userId = state.userId;
    final text = details.trim();
    if (userId == null || text.isEmpty) return;
    try {
      final saved = await _repository.saveAddress(
        userId,
        details: text,
        phone: phone.trim(),
        cityId: state.selectedCity?.id,
      );
      if (isClosed) return;
      emit(
        state.copyWith(
          addressLabel: saved.details,
          addresses: [...state.addresses, saved],
          errorMessage: () => null,
        ),
      );
    } on StoreCartException catch (e) {
      if (isClosed) return;
      // A store app cannot carry the saved-addresses feature (the server's
      // resolver rejects it for the store template), yet the order still needs
      // an address. The typed one rides the order and the customer is told it
      // did not join the saved list.
      emit(
        state.copyWith(
          addressLabel: text,
          errorMessage: () =>
              StoreCartStrings.forAppLanguage.addressNotSaved(_failure(e)),
        ),
      );
    }
  }

  /// Picks an address the server holds; its city comes with it when the app
  /// still offers that city.
  Future<void> selectSavedAddress(StoreAddress address) async {
    emit(state.copyWith(addressLabel: address.details));
    if (address.cityId.isEmpty) return;
    final city = state.cities.where((c) => c.id == address.cityId).firstOrNull;
    if (city != null) await selectCity(city);
  }

  /// The s7 city pick: the server prices the delivery for it, so the cart is
  /// re-read instead of a price being worked out here.
  Future<void> selectCity(StoreShippingCity? city) async {
    final userId = state.userId;
    emit(state.copyWith(selectedCity: () => city, errorMessage: () => null));
    if (userId == null) return;
    await _refresh(userId);
  }

  /// Applies the customer's code. The server checks it and owns the discount;
  /// the cart it answers is the truth, and a refused code leaves it alone.
  Future<void> applyCoupon(String code) async {
    final userId = state.userId;
    final trimmed = code.trim();
    if (userId == null || state.couponBusy) return;
    if (trimmed.isEmpty) {
      // Measured live: tapping تطبيق with nothing typed did nothing at all, so
      // the customer could not tell the button from a broken one.
      emit(
        state.copyWith(
          couponError: () => StoreCartStrings.forAppLanguage.writeCouponFirst,
        ),
      );
      return;
    }
    emit(state.copyWith(couponBusy: true, couponError: () => null));
    try {
      final cart = await _repository.applyCoupon(
        userId,
        trimmed,
        _shipping,
        cityId: state.selectedCity?.id,
      );
      emit(
        state.copyWith(
          status: StoreCartStatus.ready,
          cart: cart,
          couponBusy: false,
        ),
      );
    } on StoreCartException catch (e) {
      emit(state.copyWith(couponBusy: false, couponError: () => _failure(e)));
    }
  }

  /// Takes the coupon off the cart, through the server that priced it.
  Future<void> removeCoupon() async {
    final userId = state.userId;
    if (userId == null || state.couponBusy) return;
    emit(state.copyWith(couponBusy: true, couponError: () => null));
    try {
      final cart = await _repository.removeCoupon(
        userId,
        _shipping,
        cityId: state.selectedCity?.id,
      );
      emit(
        state.copyWith(
          status: StoreCartStatus.ready,
          cart: cart,
          couponBusy: false,
        ),
      );
    } on StoreCartException catch (e) {
      emit(state.copyWith(couponBusy: false, couponError: () => _failure(e)));
    }
  }

  Future<void> _refresh(String userId) async {
    try {
      final cart = await _repository.view(
        userId,
        _shipping,
        cityId: state.selectedCity?.id,
      );
      emit(state.copyWith(status: StoreCartStatus.ready, cart: cart));
    } on StoreCartException catch (e) {
      emit(
        state.copyWith(
          status: StoreCartStatus.failure,
          errorMessage: () => _failure(e),
        ),
      );
    }
  }

  /// Adds run one at a time. Two taps landing together would each read the
  /// same cart, both miss the existing line and append a second row of one;
  /// the queue keeps the customer's taps in order so the second one merges.
  /// Serialises add-to-cart calls. Created on first use: a future made at
  /// construction time belongs to whatever zone built the cubit, and awaiting
  /// it from another zone (a widget test's `runAsync`) never completes, which
  /// hung the checkout flow test forever.
  Future<void>? _addQueue;

  /// The host calls this when a catalog feature emits its add-to-cart
  /// event (rule 11 wiring lives in the host).
  /// True only when the line really landed in the cart. A null user or a
  /// server refusal comes back as false, so the screen can stop claiming an
  /// add that never happened.
  Future<bool> addProduct({
    required String productId,
    required int quantity,
    String? sizeLabel,
    String? colorLabel,
  }) {
    final next = (_addQueue ?? Future<void>.value()).then<bool>(
      (_) => _addProductNow(
        productId: productId,
        quantity: quantity,
        sizeLabel: sizeLabel,
        colorLabel: colorLabel,
      ),
    );
    _addQueue = next.catchError((Object _) => false);
    return next;
  }

  Future<bool> _addProductNow({
    required String productId,
    required int quantity,
    String? sizeLabel,
    String? colorLabel,
  }) async {
    final userId = state.userId ?? userIdProvider?.call();
    if (userId == null) return false;
    if (state.userId == null) {
      // An add before the first load adopts the host's user, so the cart
      // screen that opens next is that user's cart and holds this line.
      emit(state.copyWith(userId: userId));
    }
    // The same product in the same size and colour is one line whose
    // quantity grows, the way the restaurant cart merges a dish. A second row
    // for the same thing reads as a mistake and doubles the customer's work
    // to remove it.
    final existing = state.cart?.entries.where(
      (e) =>
          e.productId == productId &&
          e.sizeLabel == (sizeLabel ?? '') &&
          e.colorLabel == (colorLabel ?? ''),
    );
    if (existing != null && existing.isNotEmpty) {
      final line = existing.first;
      await changeQuantity(line.id, line.quantity + quantity);
      return true;
    }
    try {
      final cart = await _repository.add(
        userId,
        productId: productId,
        quantity: quantity,
        sizeLabel: sizeLabel,
        colorLabel: colorLabel,
        shipping: _shipping,
        cityId: state.selectedCity?.id,
      );
      emit(state.copyWith(status: StoreCartStatus.ready, cart: cart));
      return true;
    } on StoreCartException catch (e) {
      emit(state.copyWith(errorMessage: () => _failure(e)));
      return false;
    }
  }

  Future<void> changeQuantity(String entryId, int quantity) async {
    await _mutate(
      (id) => _repository.changeQuantity(
        id,
        entryId,
        quantity,
        _shipping,
        cityId: state.selectedCity?.id,
      ),
    );
  }

  Future<void> remove(String entryId) async {
    await _mutate(
      (id) => _repository.remove(
        id,
        entryId,
        _shipping,
        cityId: state.selectedCity?.id,
      ),
    );
  }

  /// The s6 تفريغ action.
  Future<void> clear() async {
    await _mutate(
      (id) => _repository.clear(id, _shipping, cityId: state.selectedCity?.id),
    );
  }

  Future<void> _mutate(
    Future<StoreCartView> Function(String userId) call,
  ) async {
    final userId = state.userId;
    if (userId == null) return;
    try {
      final cart = await call(userId);
      emit(state.copyWith(status: StoreCartStatus.ready, cart: cart));
    } on StoreCartException catch (e) {
      emit(state.copyWith(errorMessage: () => _failure(e)));
    }
  }

  /// The s7 shipping-option tap; re-prices through the backend.
  Future<void> selectShipping(ShippingMethod method) async {
    final userId = state.userId;
    if (userId == null) return;
    try {
      final cart = await _repository.view(
        userId,
        method,
        cityId: state.selectedCity?.id,
      );
      emit(state.copyWith(status: StoreCartStatus.ready, cart: cart));
    } on StoreCartException catch (e) {
      emit(state.copyWith(errorMessage: () => _failure(e)));
    }
  }

  /// Picking an address answers the "write an address first" line: the
  /// reason is gone the moment the requirement is met, so the customer never
  /// reads a complaint about something they just fixed.
  void selectAddress(String label) =>
      emit(state.copyWith(addressLabel: label, errorMessage: () => null));

  void selectPayment(String label) => emit(state.copyWith(paymentLabel: label));

  /// The s7 تأكيد الطلب tap when a payment step may come first: announces
  /// the total and lets the host decide. The order is placed by
  /// [confirmOrder] once the host says so.
  void startCheckout() {
    if (state.checkingOut) return;
    if (state.addressLabel.trim().isEmpty) {
      emit(
        state.copyWith(
          errorMessage: () => StoreCartStrings.forAppLanguage.writeAddressFirst,
        ),
      );
      return;
    }
    if (state.cart?.needsCity == true && state.selectedCity == null) {
      emit(
        state.copyWith(
          errorMessage: () => StoreCartStrings.forAppLanguage.pickCityFirst,
        ),
      );
      return;
    }
    final total = state.cart?.total ?? 0;
    if (total <= 0) {
      // A tap always answers: an empty cart says so instead of a dead button.
      emit(
        state.copyWith(
          errorMessage: () => StoreCartStrings.forAppLanguage.emptyCartAddFirst,
        ),
      );
      return;
    }
    emit(state.copyWith(errorMessage: () => null));
    _eventBus.emit(StoreCheckoutStarted(total));
  }

  /// Announces the order [confirmOrder] placed with `announce: false`, once
  /// the payment behind it has really gone through. Without this the customer
  /// would be left on the cart with no confirmation after paying.
  void announceLastOrder() {
    final result = state.lastOrder;
    if (result == null) return;
    _announce(result);
  }

  void _announce(StoreCheckoutResult result) {
    _eventBus.emit(
      StoreOrderPlaced(
        orderNumber: result.orderNumber,
        itemCount: result.itemCount,
        total: result.total,
        shippingLabel: result.shippingMethod.label,
        addressLabel: result.addressLabel,
        etaLabel: result.shippingMethod.eta,
      ),
    );
  }

  /// Places the order and emits StoreOrderPlaced.
  ///
  /// [announce] is false when the order is registered only so an online
  /// payment can be started against it: the customer must never see a
  /// confirmation before the gateway answers. The order is announced later,
  /// after the payment really succeeds, by [announceLastOrder].
  Future<void> confirmOrder({bool announce = true}) async {
    if (state.checkingOut) return;
    if (state.addressLabel.trim().isEmpty) {
      emit(
        state.copyWith(
          errorMessage: () => StoreCartStrings.forAppLanguage.writeAddressFirst,
        ),
      );
      return;
    }
    if (state.cart?.needsCity == true && state.selectedCity == null) {
      emit(
        state.copyWith(
          errorMessage: () => StoreCartStrings.forAppLanguage.pickCityFirst,
        ),
      );
      return;
    }
    final userId = state.userId;
    if (userId == null) {
      // A tap that cannot place the order still has to answer: a button that
      // does nothing looks broken, and the user cannot tell why.
      emit(
        state.copyWith(
          checkingOut: false,
          errorMessage: () => StoreCartStrings.forAppLanguage.cannotConfirmNow,
        ),
      );
      return;
    }
    emit(state.copyWith(checkingOut: true, errorMessage: () => null));
    try {
      final result = await _repository.checkout(
        userId,
        addressLabel: state.addressLabel,
        shipping: _shipping,
        paymentLabel: state.paymentLabel,
        cityId: state.selectedCity?.id,
      );
      emit(state.copyWith(checkingOut: false, lastOrder: () => result));
      await _refresh(userId);
      if (announce) _announce(result);
    } on StoreCartException catch (e) {
      emit(state.copyWith(checkingOut: false, errorMessage: () => _failure(e)));
    } catch (_) {
      // Anything else (a timeout, a bad body) used to escape and leave the
      // button spinning forever, which reads as "the button does nothing".
      emit(
        state.copyWith(
          checkingOut: false,
          errorMessage: () => StoreCartStrings.forAppLanguage.serverNoAnswer,
        ),
      );
    }
  }
}
