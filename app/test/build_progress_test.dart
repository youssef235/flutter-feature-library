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

  testWidgets('shows step, count, elapsed and the estimate label', (t) async {
    await pump(t, BuildProgress.fromJson(_json()));
    expect(find.byKey(const Key('build_step')), findsOneWidget);
    expect(find.text('الخطوة 6 من 11'), findsOneWidget);
    expect(find.text('الوقت: 05:12'), findsOneWidget);
    expect(find.textContaining('تقدير تقريبي'), findsOneWidget);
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

  testWidgets('a DONE build shows only the outcome, no time numbers', (
    t,
  ) async {
    await pump(t, BuildProgress.fromJson({..._json(), 'phase': 'DONE'}));
    expect(find.text('اكتمل البناء'), findsOneWidget);
    expect(find.byKey(const Key('build_elapsed')), findsNothing);
    expect(find.byKey(const Key('build_step_count')), findsNothing);
    expect(find.byKey(const Key('build_estimate')), findsNothing);
  });
}
