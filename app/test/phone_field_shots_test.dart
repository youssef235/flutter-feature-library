import 'package:app_core/app_core.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_auth/src/presentation/screens/register_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'goldens/golden_support.dart';

/// Screenshots of the phone field, for the owner to look at: empty, a typed
/// number, the country list open, the email tab after the phone tab, and the
/// same in dark. Written with `--update-goldens`, not compared.
void main() {
  setUpAll(loadGoldenFonts);

  late AuthCubit cubit;
  late EventBus bus;

  setUp(() {
    bus = EventBus();
    cubit = AuthCubit(
      repository: FakeAuthRepository(latency: const Duration(milliseconds: 1)),
      eventBus: bus,
    );
  });

  tearDown(() async {
    await cubit.close();
    await bus.dispose();
  });

  Future<void> shot(
    WidgetTester tester,
    String name, {
    bool dark = false,
    Future<void> Function(WidgetTester)? then,
  }) async {
    await pumpGolden(
      tester,
      BlocProvider.value(
        value: cubit,
        child: MaterialApp(
          theme: dark ? AppTheme.dark() : AppTheme.light(),
          home: const RegisterScreen(config: AuthConfig(appName: 'مطعم الشرق')),
        ),
      ),
      size: const Size(430, 900),
    );
    await tester.tap(find.text('بالموبايل'));
    await tester.pump(const Duration(milliseconds: 200));
    if (then != null) await then(tester);
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('shots/$name.png'),
    );
  }

  testWidgets('phone field, empty', (t) async {
    await shot(t, 'phone_empty');
  });

  testWidgets('phone field, typed', (t) async {
    await shot(
      t,
      'phone_typed',
      then: (t) async {
        await t.enterText(
          find.byKey(const Key('auth.identifier')),
          '01012345678',
        );
        await t.pump(const Duration(milliseconds: 200));
      },
    );
  });

  testWidgets('country list open', (t) async {
    await shot(
      t,
      'phone_country_list',
      then: (t) async {
        await t.enterText(
          find.byKey(const Key('auth.identifier')),
          '01012345678',
        );
        await t.pump(const Duration(milliseconds: 150));
        await t.tap(find.byKey(const Key('auth.dialCode')));
        await t.pumpAndSettle();
      },
    );
  });

  testWidgets('email tab after the phone tab', (t) async {
    await shot(
      t,
      'tabs_email_after_phone',
      then: (t) async {
        await t.enterText(
          find.byKey(const Key('auth.identifier')),
          '01012345678',
        );
        await t.pump(const Duration(milliseconds: 150));
        await t.tap(find.text('بالإيميل'));
        await t.pump(const Duration(milliseconds: 200));
      },
    );
  });

  testWidgets('phone field, dark', (t) async {
    await shot(
      t,
      'phone_typed_dark',
      dark: true,
      then: (t) async {
        await t.enterText(
          find.byKey(const Key('auth.identifier')),
          '01012345678',
        );
        await t.pump(const Duration(milliseconds: 200));
      },
    );
  });
}
