import 'package:app_core/app_core.dart';
import 'package:feature_addresses/feature_addresses.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the addresses screen speaks the app language', (tester) async {
    // The owner picks Arabic or English per app; these screens used to answer
    // in Arabic whatever that choice said: the title, the empty state, the add
    // button, and every card and dialog below them.
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final cubit = AddressesCubit(
      repository: FakeAddressesRepository(),
      eventBus: EventBus(),
    );
    await tester.runAsync(() => cubit.loadFor('u-1'));

    AppMoney.apply(languageCode: 'en');
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const AddressesScreen(
            config: AddressesConfig(),
            strings: AddressesStrings.en,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Saved addresses'), findsOneWidget);
    expect(find.text('No saved addresses yet'), findsOneWidget);
    expect(find.text('Add a new address'), findsOneWidget);
    for (final arabic in [
      'العناوين المحفوظة',
      'لا توجد عناوين محفوظة بعد',
      'إضافة عنوان جديد',
    ]) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }

    // The dialog's own words, reached through the add button.
    await tester.tap(find.byKey(const Key('addresses.add')));
    await tester.pumpAndSettle();
    // The dialog's title and the screen's button behind it both say this.
    expect(find.text('Add a new address'), findsWidgets);
    String? labelOf(Key k) =>
        tester.widget<TextField>(find.byKey(k)).decoration?.labelText;
    expect(labelOf(const Key('addresses.label')), 'Address name');
    expect(labelOf(const Key('addresses.details')), 'The address in detail');
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
    for (final arabic in ['اسم العنوان', 'العنوان بالتفصيل', 'إلغاء', 'حفظ']) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });

  testWidgets('a saved card and its dialogs speak the app language', (
    tester,
  ) async {
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final cubit = AddressesCubit(
      repository: FakeAddressesRepository(),
      eventBus: EventBus(),
    );
    await tester.runAsync(() => cubit.loadFor('u-1'));

    AppMoney.apply(languageCode: 'en');
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const AddressesScreen(
            config: AddressesConfig(),
            strings: AddressesStrings.en,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.byKey(const Key('addresses.add')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('addresses.label')), 'Home');
    await tester.enterText(
      find.byKey(const Key('addresses.details')),
      '12 Tahrir St, floor 3',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('addresses.save')));
    await tester.pumpAndSettle();

    expect(find.text('Default'), findsOneWidget);
    expect(find.text('Edit'), findsOneWidget);
    expect(find.text('Delete'), findsOneWidget);
    for (final arabic in ['الافتراضي', 'تعديل', 'حذف']) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }

    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Delete the address'), findsOneWidget);
    expect(find.text('Delete "Home" for good?'), findsOneWidget);
    for (final arabic in ['حذف العنوان', 'إلغاء']) {
      expect(find.text(arabic), findsNothing, reason: arabic);
    }
  });

  testWidgets('the address dialogs are laid out in the app language', (
    tester,
  ) async {
    // The dialogs wrapped themselves in a right-to-left Directionality, so an
    // English app opened an English dialog laid out for Arabic.
    addTearDown(AppMoney.reset);
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final cubit = AddressesCubit(
      repository: FakeAddressesRepository(),
      eventBus: EventBus(),
    );
    await tester.runAsync(() => cubit.loadFor('u-1'));

    AppMoney.apply(languageCode: 'en');
    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(
          value: cubit,
          child: const AddressesScreen(
            config: AddressesConfig(),
            strings: AddressesStrings.en,
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.text('Add a new address'));
    await tester.pumpAndSettle();

    expect(
      Directionality.of(tester.element(find.byType(AlertDialog))),
      TextDirection.ltr,
    );
  });
}
