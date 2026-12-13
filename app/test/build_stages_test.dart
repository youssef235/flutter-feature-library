import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:banna_app/ui/build_stages.dart';

void main() {
  const stages = [
    StageEntry('بنجهّز إعدادات التطبيق'),
    StageEntry('بنركّب الميزات اللي اخترتها'),
    StageEntry('بنسجّل التطبيق على حسابك'),
  ];

  testWidgets('every stage is on screen, the first one is the one running',
      (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(body: BuildStagesView(stages: stages)),
    ));
    for (var i = 0; i < stages.length; i++) {
      expect(find.byKey(Key('build.stage.$i')), findsOneWidget);
      expect(find.text(stages[i].label), findsOneWidget);
    }
    // The position is stated in words, not as a percentage.
    expect(find.text('المرحلة ١ من ٣'), findsOneWidget);
    expect(find.byKey(const Key('build.position')), findsOneWidget);
    // No estimate from the server yet: the line is the real elapsed time, and
    // nothing on screen claims a percentage.
    expect(find.byKey(const Key('build.eta')), findsOneWidget);
    expect(find.textContaining('%'), findsNothing);
    expect(find.textContaining('فاضل'), findsNothing);
  });

  testWidgets('with estimates the stage advances and a remaining time shows',
      (tester) async {
    var now = DateTime(2026, 12, 11, 14, 0, 0);
    await tester.pumpWidget(MaterialApp(
      home: Scaffold(
        body: BuildStagesView(
          stages: const [
            StageEntry('أ', estimate: Duration(seconds: 4)),
            StageEntry('ب', estimate: Duration(seconds: 6)),
          ],
          startedAt: DateTime(2026, 12, 11, 14, 0, 0),
          now: () => now,
        ),
      ),
    ));
    // Position and the time left share the line.
    expect(find.text('المرحلة ١ من ٢ · فاضل حوالي 0:10'), findsOneWidget);
    // Into the second stage.
    now = DateTime(2026, 12, 11, 14, 0, 5);
    await tester.pump(const Duration(seconds: 1));
    // One second into the second stage: 6s median minus the 1s already spent.
    expect(find.text('المرحلة ٢ من ٢ · فاضل حوالي 0:05'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

// The bar must run in reading order: in an RTL screen the first stage starts at
// the right edge, so the segment for stage 0 sits right of the last one.

  testWidgets('the first segment sits at the right edge in Arabic', (tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: BuildStagesView(stages: stages)),
      ),
    ));
    final first = tester.getRect(find.byKey(const Key('build.segment.0')));
    final last = tester.getRect(find.byKey(const Key('build.segment.2')));
    expect(first.left, greaterThan(last.left));
    expect(first.width, moreOrLessEquals(last.width, epsilon: 1));
  });
}
