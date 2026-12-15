import 'package:banna_app/app_pages.dart';
import 'package:banna_app/apps_api.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, dynamic> _json({String name = 'Build APK (debug signing, v1)'}) => {
  'phase': 'RUNNING',
  'stepName': name,
  'stepIndex': 6,
  'stepTotal': 11,
  'stepsCompleted': 5,
  'elapsedSeconds': 312,
  'estimatedTotalSeconds': 540,
  'percent': 58,
  'estimate': true,
};

void main() {
  test('progress parses the backend contract', () {
    final p = BuildProgress.fromJson(_json())!;
    expect(p.stepIndex, 6);
    expect(p.stepTotal, 11);
    expect(p.elapsedSeconds, 312);
    expect(p.percent, 58);
    expect(p.estimate, isTrue);
    expect(p.stepLabel, 'بناء ملف الـ APK');
  });

  test('missing, null or empty progress is null, not a made-up value', () {
    expect(BuildProgress.fromJson(null), isNull);
    expect(BuildProgress.fromJson('x'), isNull);
    expect(BuildProgress.fromJson({'stepTotal': 0}), isNull);
    final b = AppBuild.fromJson({
      'buildId': 'b',
      'appId': 'a',
      'status': 'IN_PROGRESS',
      'progress': null,
    });
    expect(b.progress, isNull);
  });

  test('an unknown step keeps the name the build job reported', () {
    final p = BuildProgress.fromJson(_json(name: 'Strange step'))!;
    expect(p.stepLabel, 'Strange step');
  });

  Future<void> pump(WidgetTester t, BuildProgress? p) => t.pumpWidget(
    MaterialApp(
      home: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: BuildProgressView(progress: p)),
      ),
    ),
  );

  testWidgets('shows step, count, how long it has run, and no percentage', (
    t,
  ) async {
    await pump(t, BuildProgress.fromJson(_json()));
    expect(find.byKey(const Key('build_step')), findsOneWidget);
    // The page counts in Arabic-Indic digits, like the rest of the platform
    // (7ec7ff4 unified the numbers): 6/11 and 312s (5 minutes).
    expect(find.text('الخطوة ٦ من ١١'), findsOneWidget);
    expect(find.text('البناء شغال من ٥ دقايق'), findsOneWidget);
    expect(find.textContaining('مش نسبة دقيقة'), findsOneWidget);
    // The number the server sends can sit still for half an hour, so it is
    // never printed as if it were the real progress.
    expect(find.textContaining('٪'), findsNothing);
    final bar = t.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, closeTo(.58, .001));
  });

  testWidgets('without progress the bar is indeterminate and no steps show', (
    t,
  ) async {
    await pump(t, null);
    expect(find.byKey(const Key('build_step')), findsNothing);
    final bar = t.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, isNull);
  });

  testWidgets('with no progress the wait is counted from the start time', (
    t,
  ) async {
    await t.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: BuildProgressView(
              progress: null,
              startedAt: DateTime.now().subtract(const Duration(minutes: 12)),
            ),
          ),
        ),
      ),
    );
    expect(find.text('البناء شغال من ١٢ دقيقة'), findsOneWidget);
    expect(find.byKey(const Key('build_step')), findsNothing);
    expect(find.textContaining('٪'), findsNothing);
  });

  testWidgets('the last log line shows when the server sends one', (t) async {
    await t.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: BuildProgressView(
              progress: BuildProgress.fromJson(_json()),
              logLine: 'Running Gradle task assembleRelease',
            ),
          ),
        ),
      ),
    );
    final line = t.widget<Text>(find.byKey(const Key('build_log_tail')));
    expect(line.data, 'Running Gradle task assembleRelease');
    expect(find.text('آخر سطر في لوج البناء'), findsOneWidget);
  });

  test('a build carries the time the server accepted it', () {
    final b = AppBuild.fromJson({
      'buildId': 'b',
      'appId': 'a',
      'status': 'IN_PROGRESS',
      'createdAt': '2026-12-08T16:14:12.960517Z',
    });
    expect(b.createdAt, DateTime.utc(2026, 12, 8, 16, 14, 12, 960, 517));
  });

  testWidgets('a DONE build shows only the outcome, no time numbers', (
    t,
  ) async {
    await pump(t, BuildProgress.fromJson({..._json(), 'phase': 'DONE'}));
    expect(find.text('اكتمل البناء'), findsOneWidget);
    expect(find.byKey(const Key('build_elapsed')), findsNothing);
    expect(find.byKey(const Key('build_step_count')), findsNothing);
    expect(find.byKey(const Key('build_estimate')), findsNothing);
  });

  testWidgets('a build nobody can read stops showing a running clock', (
    t,
  ) async {
    await t.pumpWidget(
      MaterialApp(
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            body: BuildProgressView(
              progress: null,
              startedAt: DateTime.now().subtract(const Duration(minutes: 44)),
              stale: true,
            ),
          ),
        ),
      ),
    );
    expect(
      find.text('مش قادرين نقرا حالة البناء. بنحاول تاني…'),
      findsOneWidget,
    );
    expect(find.textContaining('البناء شغال من'), findsNothing);
  });
}
