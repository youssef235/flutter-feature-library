import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:banna_app/apps_api.dart';
import 'package:banna_app/ui/build_stages.dart';
import 'package:banna_app/ui/pui.dart';

/// The payload the backend now sends for a GitHub build.
const _payload = {
  'buildId': 'b-gh-1',
  'appId': 'a1',
  'status': 'IN_PROGRESS',
  'executor': 'github',
  'createdAt': '2026-12-11T20:00:00Z',
  'stages': [
    {'key': 'prepare', 'label': 'prepare', 'status': 'DONE', 'medianMs': 3000},
    {'key': 'branding', 'label': 'branding', 'status': 'PENDING', 'medianMs': null},
    {'key': 'signing', 'label': 'signing', 'status': 'PENDING', 'medianMs': 2000},
    {'key': 'apk', 'label': 'apk', 'status': 'RUNNING', 'medianMs': 83000},
    {'key': 'aab', 'label': 'aab', 'status': 'PENDING', 'medianMs': 59000},
  ],
};

List<StageEntry> _entries(AppBuild b) => [
      for (final s in b.stages)
        StageEntry(s.title, key: s.key, status: s.status.name.toUpperCase(), estimate: s.medianMs),
    ];

void main() {
  test('the real payload gives five named stages and the running one', () {
    final build = AppBuild.fromJson(_payload);
    expect(build.stages.length, 5);
    expect(build.stages.map((s) => s.title).toList(),
        ['تجهيز المشروع', 'الثيم والاسم والأيقونة', 'التوقيع', 'بناء APK', 'بناء AAB']);
    expect(build.stages[3].medianMs, const Duration(milliseconds: 83000));
    expect(build.stages[1].medianMs, isNull);
    expect(StageEntry.activeIndexFrom(_entries(build)), 3);
  });

  testWidgets('the screen shows the stage list, the running stage and the time left',
      (tester) async {
    final build = AppBuild.fromJson(_payload);
    await tester.pumpWidget(MaterialApp(
      theme: Pui.theme(),
      home: Scaffold(
        body: BuildStagesView(
          stages: _entries(build),
          activeIndex: StageEntry.activeIndexFrom(_entries(build)),
          followEstimates: false,
          startedAt: DateTime.now().subtract(const Duration(seconds: 5)),
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 300));

    for (final stage in build.stages) {
      expect(find.text(stage.title), findsOneWidget, reason: stage.key);
    }
    // Fourth of five, because apk is the one running, and the time left in
    // the same line: 83s + 59s.
    expect(find.text('المرحلة ٤ من ٥ · فاضل حوالي 2:22'), findsOneWidget);
    // Each stage that has a median says how long it usually takes.
    expect(find.text('المتوقع 0:03'), findsOneWidget); // prepare
    expect(find.text('المتوقع 1:23'), findsOneWidget); // apk
    expect(find.text('المتوقع 0:59'), findsOneWidget); // aab
    // branding has no median yet: a quiet dash, not empty space and not a
    // number.
    expect(find.text('—'), findsOneWidget);
    // The running stage's bar segment is taller than the ones around it, so a
    // glance at the bars says which stage is moving.
    final running = tester.getRect(find.byKey(const Key('build.segment.3')));
    final pending = tester.getRect(find.byKey(const Key('build.segment.4')));
    expect(running.height, greaterThan(pending.height));

    // New text, so check the family on it: the position line and a stage name.
    final position = tester.renderObject<RenderParagraph>(
      find.byKey(const Key('build.position')),
    );
    expect(position.text.style?.fontFamily, Pui.font);
    final stageRow = tester.renderObject<RenderParagraph>(
      find.descendant(
        of: find.byKey(const Key('build.stage.0')),
        matching: find.text('تجهيز المشروع'),
      ),
    );
    expect(stageRow.text.style?.fontFamily, Pui.font);
  });

  testWidgets('with no median for a stage still ahead, the line says «على الأقل»',
      (tester) async {
    const stages = [
      StageEntry('أ', status: 'DONE', estimate: Duration(seconds: 3)),
      StageEntry('ب', status: 'RUNNING'),
      StageEntry('ج', status: 'PENDING', estimate: Duration(seconds: 20)),
    ];
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: BuildStagesView(stages: stages, activeIndex: 1, followEstimates: false),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('المرحلة ٢ من ٣ · فاضل 0:20 على الأقل'), findsOneWidget);
  });

  testWidgets('with no medians at all there is no number, only the position',
      (tester) async {
    const stages = [
      StageEntry('أ', status: 'DONE'),
      StageEntry('ب', status: 'RUNNING'),
      StageEntry('ج', status: 'PENDING'),
    ];
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: BuildStagesView(stages: stages, activeIndex: 1, followEstimates: false),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('المرحلة ٢ من ٣'), findsOneWidget);
    expect(find.textContaining('فاضل'), findsNothing);
    expect(find.textContaining('المتوقع'), findsNothing);
    expect(find.textContaining('%'), findsNothing);
  });
}
