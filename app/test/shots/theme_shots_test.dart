import 'dart:io';

import 'package:app_core/app_core.dart';
import 'package:feature_booking_catalog/feature_booking_catalog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'shot_support.dart';

/// Renders the same screen under two theme configs to /tmp/shots.
/// Run with `SHOTS=1 flutter test test/shots/theme_shots_test.dart`.
void main() {
  if (Platform.environment['SHOTS'] != '1') return;
  setUpAll(loadShotFonts);
  tearDown(MidnightThemeConfig.reset);

  Future<void> render(WidgetTester tester, String out) async {
    final bus = EventBus();
    final cubit = BookingCatalogCubit(
      repository: FakeBookingCatalogRepository(),
      eventBus: bus,
    );
    await shoot(
      tester,
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: BlocProvider.value(
          value: cubit,
          child: const BookingHomeScreen(config: BookingCatalogConfig()),
        ),
      ),
      const Size(390, 844),
      out,
      before: cubit.load,
    );
    await bus.dispose();
  }

  testWidgets(
    'default theme',
    (tester) => render(tester, '/tmp/shots/theme_default.png'),
  );
  testWidgets('light generated app', (tester) async {
    MidnightThemeConfig.light = true;
    MidnightThemeConfig.apply({
      'primaryColor': '#E11D48',
      'secondaryColor': '#7C3AED',
    });
    await render(tester, '/tmp/shots/theme_light.png');
  });
  testWidgets('custom theme', (tester) async {
    MidnightThemeConfig.apply({
      'primaryColor': '#E11D48',
      'secondaryColor': '#7C3AED',
    });
    await render(tester, '/tmp/shots/theme_custom.png');
  });
}
