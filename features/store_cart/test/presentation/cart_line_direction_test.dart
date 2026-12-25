/// A stored value inside an English cart line keeps its own run.
///
/// The line joins the size, the colour and the price with dashes. An Arabic
/// colour between two neutral dashes used to pull the price across itself, so
/// an English row read «Size L — 350 — أسود EGP × 2». The colour is now
/// isolated, and the price stays whole.
library;

import 'package:app_core/app_core.dart';
import 'package:feature_store_cart/feature_store_cart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  tearDown(AppMoney.reset);

  testWidgets('an English cart line keeps its price whole', (tester) async {
    AppMoney.apply(languageCode: 'en');
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final cubit = StoreCartCubit(
      repository: FakeStoreCartRepository(),
      eventBus: EventBus(),
    );
    await tester.runAsync(() => cubit.loadFor('u1'));

    await tester.pumpWidget(
      MaterialApp(
        home: BlocProvider.value(value: cubit, child: const StoreCartScreen()),
      ),
    );
    await tester.pumpAndSettle();

    final lines = tester
        .widgetList<Text>(find.byType(Text))
        .map((t) => t.data ?? '')
        .where((d) => d.contains('Size L'))
        .toList();
    expect(lines, isNotEmpty, reason: 'no cart line to measure');

    for (final line in lines) {
      // The colour sits in its own isolated run.
      expect(
        line.contains('\u2067'),
        isTrue,
        reason: 'the stored value is not isolated: «$line»',
      );
      // The price is one piece: no stored word between its number and its
      // currency.
      expect(
        RegExp(r'\d EGP × \d').hasMatch(line),
        isTrue,
        reason: 'the price is split by another word: «$line»',
      );
    }
  });
}
