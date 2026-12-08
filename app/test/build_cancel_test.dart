import 'package:banna_app/apps_api.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/ui/dash/apps_page.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/memory_apps_api.dart';

/// A build reports its stages and can be cancelled: the two things the build
/// outputs page shows while a build is going.
void main() {
  test('a build carries the stages the server sent, in order', () {
    final build = AppBuild.fromJson({
      'buildId': 'b-1',
      'appId': 'a-1',
      'status': 'IN_PROGRESS',
      'stages': [
        {'key': 'prepare', 'label': 'prepare', 'status': 'DONE'},
        {'key': 'branding', 'label': 'branding', 'status': 'RUNNING'},
        {'key': 'signing', 'label': 'signing', 'status': 'PENDING'},
        {'key': 'apk', 'label': 'apk', 'status': 'PENDING'},
        {'key': 'aab', 'label': 'aab', 'status': 'PENDING'},
      ],
    });
    expect(build.stages.map((s) => s.key).toList(), [
      'prepare',
      'branding',
      'signing',
      'apk',
      'aab',
    ]);
    expect(build.stages.first.status, StageStatus.done);
    expect(build.stages[1].status, StageStatus.running);
    expect(build.stages[1].title, 'الثيم والاسم والأيقونة');
    expect(build.stages.last.status, StageStatus.pending);
  });

  test('a build without stages reports none, and nothing is invented', () {
    final build = AppBuild.fromJson({
      'buildId': 'b-2',
      'appId': 'a-1',
      'status': 'SUCCESS',
    });
    expect(build.stages, isEmpty);
  });

  test('CANCELED is its own state, not a failure', () {
    final build = AppBuild.fromJson({
      'buildId': 'b-3',
      'appId': 'a-1',
      'status': 'CANCELED',
    });
    expect(build.status, BuildStatus.canceled);
    expect(build.status.label, 'ملغي');
    expect(build.status.terminal, isTrue);
  });

  test('cancelling a running build leaves it cancelled', () async {
    final api = MemoryAppsApi();
    final store = AppsStore.memory(api: api);
    store.bindUser('u-1');
    // Let the first load settle so the store holds its own instances.
    await pumpEventQueue();
    final app = await store.create(
      name: 'متجر',
      template: AppTemplate.all.first,
      components: const [],
    );
    await store.startBuild(app.id);
    final buildId = store.byId(app.id)!.build!.buildId;
    expect(store.byId(app.id)!.building, isTrue);

    await store.cancelBuild(app.id);

    // The server is the owner of the state: it was asked to cancel this
    // build, and it now reports it cancelled.
    expect(api.cancelled, [buildId]);
    final after = await api.builds('u-1', app.id);
    expect(after.first.status, BuildStatus.canceled);
    expect(after.first.status.label, 'ملغي');
    // And the store the screens read shows it too.
    expect(store.byId(app.id)!.buildStatus, BuildStatus.canceled);
  });

  test(
    'a cancelled build is its own stage on the dashboard, not a failure',
    () {
      AppProject projectWith(String status) => AppProject(
        id: 'a-1',
        name: 'متجر',
        templateId: AppTemplate.all.first.id,
        components: const [],
        createdAt: 0,
        build: AppBuild.fromJson({
          'buildId': 'b-9',
          'appId': 'a-1',
          'status': status,
        }),
      );

      final cancelled = projectWith('CANCELED');
      expect(stageOf(cancelled), AppStage.canceled);
      expect(stageLabel(stageOf(cancelled)), 'البناء اتلغى');
      expect(
        stageLabel(stageOf(cancelled)),
        isNot(stageLabel(AppStage.failed)),
      );

      // A build that actually failed still reads as failed.
      final failed = projectWith('FAILURE');
      expect(stageOf(failed), AppStage.failed);
      expect(stageLabel(stageOf(failed)), 'فشل البناء');

      final timedOut = projectWith('TIMED_OUT');
      expect(stageOf(timedOut), AppStage.failed);
    },
  );
}
