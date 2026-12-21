import 'package:app_core/app_core.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

/// The app bar's back control used to be a bare gesture with no name, so a
/// screen reader announced nothing for it. It is a button named رجوع now.
void main() {
  testWidgets('the back control is a button named رجوع', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.rtl,
        child: MediaQuery(
          data: const MediaQueryData(),
          child: Navigator(
            onGenerateRoute: (_) => PageRouteBuilder<void>(
              pageBuilder: (_, _, _) => MidnightAppBar(
                title: 'الملف الشخصي',
                onBack: () {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('رجوع'), findsOneWidget);
    handle.dispose();
  });
}
