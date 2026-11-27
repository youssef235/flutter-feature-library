import 'package:app_core/app_core.dart';
import 'package:feature_orders/feature_orders.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  CheckoutCart cart() =>
      const CheckoutCart(restaurantName: 'مطعم', lines: [], subtotal: 100);

  test('checkout cannot be confirmed without a delivery address', () async {
    final cubit = OrdersCubit(
      repository: FakeOrdersRepository(),
      eventBus: EventBus(),
    );
    await cubit.loadFor('u1');
    cubit.beginCheckout(cart());
    expect(cubit.state.draft!.canConfirm, isFalse);
    expect(cubit.state.draft!.paymentLabel, 'الدفع عند الاستلام');
    await cubit.confirm();
    expect(cubit.state.status, isNot(OrdersStatus.placed));
  });

  test('an address set later reaches the open checkout', () async {
    final cubit = OrdersCubit(
      repository: FakeOrdersRepository(),
      eventBus: EventBus(),
    );
    cubit.beginCheckout(cart());
    cubit.setDeliveryAddress('العمل — المعادي');
    expect(cubit.state.draft!.canConfirm, isTrue);
    expect(cubit.state.draft!.addressLabel, 'العمل — المعادي');
    cubit.setDeliveryAddress(null);
    expect(cubit.state.draft!.canConfirm, isFalse);
  });
}
