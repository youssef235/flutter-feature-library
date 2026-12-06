import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('AppFrame keeps the content column narrow on a wide page', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1600, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        home: AppFrame(
          child: SizedBox(key: Key('content'), width: 4000, height: 10),
        ),
      ),
    );
    final box = tester.getSize(find.byType(AppFrame));
    expect(box.width, 1600);
    final content = tester.getSize(find.byKey(const Key('content')));
    expect(content.width, 1120);
    // Centered: the same gap on both sides.
    final frame = tester.getRect(find.byType(AppFrame));
    final inner = tester.getRect(find.byKey(const Key('content')));
    expect(inner.left - frame.left, closeTo(frame.right - inner.right, 0.5));
  });

  testWidgets('AppFrame uses the space it has on a phone', (tester) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      const MaterialApp(
        home: AppFrame(
          child: SizedBox(key: Key('content'), width: 2000, height: 10),
        ),
      ),
    );
    expect(tester.getSize(find.byKey(const Key('content'))).width, 390);
  });

  testWidgets('AppFrameInsets centers a list inside the same column', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late double inset;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            inset = AppFrameInsets.of(context, maxWidth: 760);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(inset, 320);
  });

  testWidgets('AppFrameInsets keeps the phone padding on a narrow page', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    late double inset;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            inset = AppFrameInsets.of(context, maxWidth: 760);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(inset, 20);
  });
}
