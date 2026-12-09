import 'dart:async';

import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:feature_store_payment/feature_store_payment.dart';
import 'package:url_launcher/url_launcher.dart';

import '../store_part.dart';

/// The checkout hand-off between the cart and the payment screen, moved out
/// of the host so a build that composes neither package never imports one.
///
/// The cart announces a checkout with its total, the payment screen opens, and
/// the order is placed only after the payment completes (or straight away when
/// no payment feature is composed). Without this the tap on تأكيد الطلب went to
/// nobody and the button looked dead in the built app.
final class StoreCheckoutLink extends StorePart {
  const StoreCheckoutLink();

  @override
  void mount(StoreWiring w) {
    // True while an online payment is being started: the order is registered
    // with the server so the intent has an amount, but it is NOT announced, so
    // nothing reads as confirmed before the gateway answers. The completion
    // handler below announces it only when the payment really went through.
    var orderRegisteredForPayment = false;
    w.eventBus.on<StoreCheckoutStarted>().listen((event) {
      final cart = w.feature<StoreCartFeature>();
      final payment = w.feature<StorePaymentFeature>();
      final uid = w.sessionUserId();
      if (cart == null) return;
      if (payment == null || uid == null || event.total <= 0) {
        unawaited(cart.cubit.confirmOrder());
        return;
      }
      payment.orderCreator = () async {
        // The order exists before the intent: the server reads the amount
        // from it. Cash on delivery carries its own label, a card pays now.
        cart.cubit.selectPayment(
          payment.cubit.state.choice == StorePaymentChoice.cashOnDelivery
              ? 'الدفع عند الاستلام'
              : 'card',
        );
        orderRegisteredForPayment = true;
        await cart.cubit.confirmOrder(announce: false);
        return cart.cubit.state.lastOrder?.orderNumber;
      };
      payment.loadFor(uid, total: event.total);
      w.navigator()?.pushNamed(StorePaymentFeature.homeRoute);
    });
    // A card payment only counts when the gateway's own page was really shown:
    // the intent carries its URL, so the host opens it. Without this the
    // customer was asked to pay on a page that never appeared.
    w.eventBus.on<PaymentCheckoutRequested>().listen((event) {
      final url = Uri.tryParse(event.checkoutUrl);
      if (url == null || !url.hasScheme) return;
      unawaited(() async {
        try {
          await launchUrl(url, mode: LaunchMode.externalApplication);
        } catch (_) {
          // No browser to hand the page to (a test, a shell without one): the
          // intent's own state stays the source of truth.
        }
      }());
    });
    w.eventBus.on<StorePaymentCompleted>().listen((event) {
      final cart = w.feature<StoreCartFeature>();
      if (cart == null) return;
      if (orderRegisteredForPayment) {
        // The order already exists: announcing it is the confirmation the
        // customer sees after a real payment. Placing it again would create a
        // second order.
        orderRegisteredForPayment = false;
        cart.cubit.announceLastOrder();
      } else {
        // The method the user actually chose is the one the order carries.
        cart.cubit.selectPayment(event.methodLabel);
        unawaited(cart.cubit.confirmOrder());
      }
      w.navigator()?.popUntil(
        (route) => route.settings.name != StorePaymentFeature.homeRoute,
      );
    });
    final cartFeature = w.feature<StoreCartFeature>();
    final paymentsApi = w.apiClient;
    if (cartFeature != null && paymentsApi != null) {
      final payments = SpringBootStorePaymentRepository(apiClient: paymentsApi);
      cartFeature.paymentMethodsLoader = () async {
        final uid = w.sessionUserId();
        if (uid == null) return const <String>[];
        final methods = await payments.methods(uid);
        return [for (final m in methods) m.title];
      };
    }
  }
}
