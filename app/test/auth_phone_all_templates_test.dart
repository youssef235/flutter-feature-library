import 'package:app_core/app_core.dart';
import 'package:banna_app/presets/presets.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_auth/src/presentation/screens/register_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// The phone field is the app's only sign-up field, so it has to behave the
/// same in a restaurant app, a store app and a bookings app. The three
/// templates differ in their preset, not in their auth screen; this proves it
/// per template instead of assuming it.
/// What the identifier field holds, without the direction mark that keeps the
/// digits in order.
String shown(WidgetTester tester) => tester
    .widget<TextFormField>(find.byKey(const Key('auth.identifier')))
    .controller!
    .text
    .replaceAll('\u200E', '');

void main() {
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

  for (final template in ['restaurant', 'store', 'bookings']) {
    testWidgets('$template: the phone field, its key, and two separate tabs', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(900, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final preset = Presets.byId(template);
      expect(preset, isNotNull, reason: 'the $template template must exist');

      await tester.pumpWidget(
        BlocProvider.value(
          value: cubit,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: RegisterScreen(
              config: AuthConfig(appName: template),
            ),
          ),
        ),
      );
      await tester.pump();

      // The field starts on Egypt, with the number empty.
      await tester.tap(find.text('بالموبايل'));
      await tester.pump();
      expect(find.text('+20'), findsOneWidget);
      expect(
        tester
            .widget<TextFormField>(
              find.byKey(const Key('auth.identifier')),
            )
            .controller!
            .text,
        isEmpty,
        reason: 'the number itself starts empty',
      );

      // Typing keeps digits only, grouped the Egyptian way.
      await tester.enterText(
        find.byKey(const Key('auth.identifier')),
        '01012345678',
      );
      await tester.pump();
      expect(shown(tester), '010 1234 5678');

      // The email tab is its own field: empty, and it never validates a
      // phone number as an email.
      await tester.tap(find.text('بالإيميل'));
      await tester.pump();
      expect(shown(tester), isEmpty);
      await tester.tap(find.byKey(const Key('auth.submit')));
      await tester.pump();
      expect(find.text('الإيميل مطلوب'), findsOneWidget);

      // Back on the phone tab the number is still there.
      await tester.tap(find.text('بالموبايل'));
      await tester.pump();
      expect(shown(tester), '010 1234 5678');
    });
  }
}
