// Opening /store-payment loads the screen's data through StorePaymentPart.
// That load must never wipe the total a checkout just set: with total 0 the
// amount reads "—" and ادفع is disabled, so cash on delivery stopped placing
// orders on the live site (regression after per-screen store loading).
import 'package:app_core/app_core.dart';
import 'package:banna_app/connectors/store/store_payment_part.dart';
import 'package:banna_app/connectors/store_part.dart';
import 'package:feature_store_payment/feature_store_payment.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late EventBus bus;
  late FeatureContext ctx;
  late StorePaymentFeature payment;

  setUp(() {
    bus = EventBus();
    ctx = FeatureContext(eventBus: bus, storage: InMemoryKeyValueStore());
    payment = StorePaymentFeature();
    payment.init(ctx);
  });

  StoreWiring wiring() => StoreWiring(
    eventBus: bus,
    features: [payment],
    sessionUserId: () => 'u1',
  );

  test('a checkout total survives the route opening its data', () async {
    await payment.cubit.loadFor('u1', total: 843);
    expect(payment.cubit.state.total, 843);

    const StorePaymentPart().loadFor(wiring(), 'u1');
    await Future<void>.delayed(const Duration(milliseconds: 80));

    expect(payment.cubit.state.total, 843);
  });

  test('with no checkout the part still loads the methods', () async {
    expect(payment.cubit.state.total, 0);

    const StorePaymentPart().loadFor(wiring(), 'u1');
    await Future<void>.delayed(const Duration(milliseconds: 80));

    expect(payment.cubit.state.status, StorePaymentStatus.ready);
    expect(payment.cubit.state.methods, isNotEmpty);
    expect(payment.cubit.state.total, 0);
  });
}
