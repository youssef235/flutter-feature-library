import 'package:app_core/app_core.dart';
import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the shipping words follow the app language', () {
    // The two ways an order arrives were written in Arabic inside the enum, so
    // an English app's confirmation still read «توصيل» and «من ٢ لـ ٣ أيام».
    addTearDown(AppMoney.reset);

    AppMoney.reset();
    expect(ShippingMethod.delivery.label, 'توصيل');
    expect(ShippingMethod.delivery.eta, 'من ٢ لـ ٣ أيام');
    expect(ShippingMethod.pickup.label, 'استلام من الفرع');

    AppMoney.apply(languageCode: 'en');
    expect(ShippingMethod.delivery.label, 'Delivery');
    expect(ShippingMethod.delivery.eta, '2-3 days');
    expect(ShippingMethod.pickup.label, 'Pick up from the branch');
    expect(ShippingMethod.pickup.eta, 'Today');
  });
}
