import 'package:app_core/app_core.dart';
import 'package:feature_addresses/feature_addresses.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Future<AddressesCubit> _pumpScreen(
  WidgetTester tester, {
  AddressesConfig config = const AddressesConfig(),
}) async {
  final cubit = AddressesCubit(
    repository: FakeAddressesRepository(),
    eventBus: EventBus(),
    config: config,
  );
  await cubit.loadFor('u-1');
  await tester.pumpWidget(
    MaterialApp(
      home: BlocProvider.value(
        value: cubit,
        child: AddressesScreen(config: config),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return cubit;
}

void main() {
  group('Addresses screen (ro1)', () {
    testWidgets('shows the empty state and the add button', (tester) async {
      await _pumpScreen(tester);
      expect(find.text('العناوين المحفوظة'), findsOneWidget);
      expect(find.text('لا توجد عناوين محفوظة بعد'), findsOneWidget);
      expect(find.byKey(const Key('addresses.add')), findsOneWidget);
    });

    testWidgets(
      'add flow: dialog validation, card renders with default badge',
      (tester) async {
        await _pumpScreen(tester);

        await tester.tap(find.byKey(const Key('addresses.add')));
        await tester.pumpAndSettle();
        // Save stays disabled until both fields have text.
        final saveBefore = tester.widget<FilledButton>(
          find.byKey(const Key('addresses.save')),
        );
        expect(saveBefore.onPressed, isNull);

        await tester.enterText(
          find.byKey(const Key('addresses.label')),
          'المنزل',
        );
        await tester.enterText(
          find.byKey(const Key('addresses.details')),
          '١٢ شارع التحرير، الدور ٣',
        );
        await tester.pump();
        await tester.tap(find.byKey(const Key('addresses.save')));
        await tester.pumpAndSettle();

        expect(find.text('المنزل'), findsOneWidget);
        expect(find.text('١٢ شارع التحرير، الدور ٣'), findsOneWidget);
        expect(find.text('الافتراضي'), findsOneWidget);
      },
    );

    testWidgets('edit and delete flows update the list', (tester) async {
      final cubit = await _pumpScreen(tester);
      await cubit.add('المنزل', 'أول');
      await tester.pumpAndSettle();

      // Edit.
      await tester.tap(find.byKey(const Key('addresses.edit.1')));
      await tester.pumpAndSettle();
      await tester.enterText(
        find.byKey(const Key('addresses.label')),
        'بيت العيلة',
      );
      await tester.tap(find.byKey(const Key('addresses.save')));
      await tester.pumpAndSettle();
      expect(find.text('بيت العيلة'), findsOneWidget);

      // Delete with confirmation.
      await tester.tap(find.byKey(const Key('addresses.delete.1')));
      await tester.pumpAndSettle();
      expect(find.text('حذف العنوان'), findsOneWidget);
      await tester.tap(find.byKey(const Key('addresses.confirmDelete')));
      await tester.pumpAndSettle();
      expect(find.text('لا توجد عناوين محفوظة بعد'), findsOneWidget);
    });

    testWidgets('non-default cards offer تعيين كافتراضي', (tester) async {
      final cubit = await _pumpScreen(tester);
      await cubit.add('المنزل', 'أول');
      await cubit.add('الشغل', 'ثاني');
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('addresses.default.1')), findsOneWidget);
      expect(find.byKey(const Key('addresses.makeDefault.2')), findsOneWidget);

      await tester.tap(find.byKey(const Key('addresses.makeDefault.2')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('addresses.default.2')), findsOneWidget);
      expect(find.byKey(const Key('addresses.default.1')), findsNothing);
    });
  });
}
