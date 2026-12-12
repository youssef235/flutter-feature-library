import 'package:flutter_test/flutter_test.dart';
import 'package:banna_app/ui/build_stages.dart';
import 'package:banna_app/ui/dash/site_page.dart';
import 'package:banna_app/site_api.dart';

void main() {
  test('the site build stages are the server statuses, in order', () {
    expect(siteStageIndex('QUEUED'), 0);
    expect(siteStageIndex('DISPATCHED'), 1);
    expect(siteStageIndex('IN_PROGRESS'), 2);
    // An unknown status still shows the last running stage, not a crash.
    expect(siteStageIndex('SOMETHING_NEW'), 2);
    expect(siteBuildStages.length, 3);
  });

  // The shape the backend actually sends:
  // {"key":"prepare","label":"تجهيز المشروع","status":"DONE"}, ... with
  // progress.stepName / stepIndex / stepTotal beside it, and medianMs added
  // per stage later.
  const payload = [
    {'key': 'prepare', 'label': 'تجهيز المشروع', 'status': 'DONE'},
    {'key': 'branding', 'label': 'الهوية', 'status': 'RUNNING'},
    {'key': 'signing', 'label': 'التوقيع', 'status': 'PENDING'},
    {'key': 'apk', 'label': 'حزمة أندرويد', 'status': 'PENDING'},
  ];

  test('the server payload reads as stages with keys and statuses', () {
    final stages = StageEntry.fromServer(payload);
    expect(stages.map((s) => s.label).toList(),
        ['تجهيز المشروع', 'الهوية', 'التوقيع', 'حزمة أندرويد']);
    expect(stages.map((s) => s.key).toList(),
        ['prepare', 'branding', 'signing', 'apk']);
    expect(stages[0].isDone, isTrue);
    expect(stages[1].isRunning, isTrue);
    expect(stages[1].estimate, isNull);
  });

  test('the running stage is the current one, whatever the step index says', () {
    final parsed = ServerStages.fromJson(payload, progress: {
      'stepName': 'الهوية',
      'stepIndex': 2,
      'stepTotal': 4,
    });
    expect(parsed.stages.length, 4);
    expect(parsed.activeIndex, 1);
  });

  test('without a RUNNING stage the position comes from progress', () {
    const allPending = [
      {'key': 'prepare', 'label': 'أ', 'status': 'PENDING'},
      {'key': 'branding', 'label': 'ب', 'status': 'PENDING'},
      {'key': 'signing', 'label': 'ج', 'status': 'PENDING'},
    ];
    final parsed = ServerStages.fromJson(allPending,
        progress: {'stepIndex': 3, 'stepTotal': 3});
    expect(parsed.activeIndex, 2);
    expect(ServerStages.fromJson(null).stages, isEmpty);
  });

  test('medianMs is the only thing that turns on the remaining time', () {
    final withMedian = StageEntry.fromServer([
      {'key': 'prepare', 'label': 'أ', 'status': 'RUNNING', 'medianMs': 2500},
    ]);
    expect(withMedian.single.estimate, const Duration(milliseconds: 2500));
    final without = StageEntry.fromServer([
      {'key': 'prepare', 'label': 'أ', 'status': 'RUNNING'},
    ]);
    expect(without.single.estimate, isNull);
  });

  test('a site build reads the stages the backend sends with it', () {
    final build = SiteBuild.fromJson({
      'buildId': 'b1',
      'status': 'IN_PROGRESS',
      'manifestHash': 'h',
      'stale': false,
      'createdAt': '2026-12-11T13:00:00Z',
      'stages': [
        {'key': 'prepare', 'label': 'تجهيز المشروع', 'status': 'DONE'},
        {'key': 'branding', 'label': 'الهوية', 'status': 'RUNNING'},
        {'key': 'signing', 'label': 'التوقيع', 'status': 'PENDING'},
      ],
      'progress': {'stepName': 'الهوية', 'stepIndex': 2, 'stepTotal': 3},
    });
    expect(build.stages.stages.length, 3);
    expect(build.stages.activeIndex, 1);
    expect(build.stages.stages[1].label, 'الهوية');
    // A build without the field keeps the honest fallback.
    final bare = SiteBuild.fromJson({
      'buildId': 'b2',
      'status': 'QUEUED',
      'manifestHash': 'h',
      'stale': false,
    });
    expect(bare.stages.stages, isEmpty);
    expect(siteStageIndex(bare.status), 0);
  });
}
