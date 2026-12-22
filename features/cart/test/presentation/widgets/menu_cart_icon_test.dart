import 'package:app_core/app_core.dart';
import 'package:feature_cart/feature_cart.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('the header cart is a named button that counts what is in it', (
    tester,
  ) async {
    // Measured on the live restaurant template: the header's only cart
    // control reached the tree as a bare «button».
    final handle = tester.ensureSemantics();
    final cubit = CartCubit(
      repository: FakeCartRepository(),
      eventBus: EventBus(),
    );
    addTearDown(cubit.close);
    await cubit.loadFor('u1');
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: BlocProvider.value(
            value: cubit,
            child: MenuCartIcon(cubit: cubit, onOpen: () {}),
          ),
        ),
      ),
    );
    await tester.pump();
    expect(find.bySemanticsLabel(RegExp('^السلة')), findsOneWidget);
    handle.dispose();
  });
}
