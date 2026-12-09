import 'package:banna_app/restaurant_config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the restaurant template and the platform name no restaurant (the token decides); the sample name stays', () {
    expect(RestaurantDefaults.idFor(template: 'restaurant', env: ''), isEmpty);
    expect(RestaurantDefaults.idFor(template: '', env: ''), isEmpty);
    expect(
      RestaurantDefaults.nameFor(
        template: 'restaurant',
        env: '',
        appTitle: 'T',
      ),
      'T',
    );
    expect(
      RestaurantDefaults.nameFor(template: 'restaurant', env: '', appTitle: ''),
      'مطعم الشرق',
    );
  });

  test('a store or booking build never gets the restaurant defaults', () {
    for (final t in ['store', 'bookings', 'blank']) {
      expect(RestaurantDefaults.idFor(template: t, env: ''), isEmpty);
      expect(
        RestaurantDefaults.nameFor(template: t, env: '', appTitle: 'متجري'),
        'متجري',
      );
    }
  });

  test('an explicit build-time value always wins', () {
    expect(RestaurantDefaults.idFor(template: 'store', env: 'r9'), 'r9');
    expect(
      RestaurantDefaults.nameFor(
        template: 'restaurant',
        env: 'س',
        appTitle: 'T',
      ),
      'س',
    );
  });
}
