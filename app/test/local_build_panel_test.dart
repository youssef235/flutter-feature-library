import 'package:banna_app/app_pages.dart';
import 'package:banna_app/apps_store.dart';
import 'package:banna_app/local_runner.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _Fake implements LocalRunnerClient {
  _Fake({this.up = true, this.states = const []});
  bool up;
  List<LocalJob> states;
  int polls = 0;
  Map<String, dynamic>? sent;
  String? sentId;
  String? sentName;
  String? downloaded;

  @override
  Future<bool> available() async => up;

  @override
  Future<String> start({
    required String appId,
    required String appName,
    required Map<String, dynamic> blueprint,
  }) async {
    sentId = appId;
    sentName = appName;
    sent = blueprint;
    return 'job1';
  }

  @override
  Future<LocalJob> job(String id) async =>
      states[polls < states.length ? polls++ : states.length - 1];

  @override
  Future<void> download(String id, String appId) async => downloaded = id;
}

AppProject _app() => AppProject(
  id: 'app-1',
  name: 'مطعم الأمل',
  templateId: 'restaurant',
  components: ['auth', 'catalog'],
  createdAt: 0,
  settings: const {'themeMode': 'dark', 'primaryColor': '#112233'},
);

Future<void> _pump(WidgetTester tester) => tester.pumpWidget(
  MaterialApp(
    home: Scaffold(body: LocalBuildPanel(app: _app())),
  ),
);

void main() {
  tearDown(() => debugLocalRunner = const HttpLocalRunnerClient());

  test('blueprint carries only what the app stores', () {
    final bp = localBlueprint(
      template: 'restaurant',
      features: ['a'],
      settings: const {'themeMode': 'dark', 'secondaryColor': ''},
    );
    expect(bp, {
      'template': 'restaurant',
      'features': ['a'],
      'themeMode': 'dark',
    });
  });

  testWidgets('no runner: says so and offers a recheck, no build button', (
    tester,
  ) async {
    debugLocalRunner = _Fake(up: false);
    await _pump(tester);
    await tester.pump();
    expect(find.byKey(const Key('local_build')), findsNothing);
    expect(find.byKey(const Key('local_recheck')), findsOneWidget);
    expect(find.textContaining('run.ps1'), findsOneWidget);
  });

  testWidgets(
    'build on my computer: sends the app, shows progress, downloads',
    (tester) async {
      final fake = _Fake(
        states: const [
          LocalJob(state: 'exporting', step: 'تجهيز الكود المصدري'),
          LocalJob(state: 'building', step: 'بناء الـ APK', lastLine: 'Gradle'),
          LocalJob(state: 'done', step: 'جاهز', bytes: 100),
        ],
      );
      debugLocalRunner = fake;
      await _pump(tester);
      await tester.pump();
      await tester.tap(find.byKey(const Key('local_build')));
      await tester.pump();
      await tester.pump();
      expect(fake.sentId, 'app-1');
      expect(fake.sentName, 'مطعم الأمل');
      expect(fake.sent, {
        'template': 'restaurant',
        'features': ['auth', 'catalog'],
        'themeMode': 'dark',
        'primaryColor': '#112233',
      });
      expect(find.byKey(const Key('local_progress')), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      expect(find.text('بناء الـ APK'), findsOneWidget);
      expect(find.text('Gradle'), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      expect(find.byKey(const Key('local_download')), findsOneWidget);
      await tester.tap(find.byKey(const Key('local_download')));
      await tester.pump();
      expect(fake.downloaded, 'job1');
    },
  );

  testWidgets('failed build shows the error and offers to retry', (
    tester,
  ) async {
    debugLocalRunner = _Fake(
      states: const [
        LocalJob(state: 'failed', step: 'فشل', error: 'flutter not found'),
      ],
    );
    await _pump(tester);
    await tester.pump();
    await tester.tap(find.byKey(const Key('local_build')));
    await tester.pump();
    await tester.pump();
    expect(find.byKey(const Key('local_failed')), findsOneWidget);
    expect(find.textContaining('flutter not found'), findsOneWidget);
    expect(find.text('جرّب مجددًا'), findsOneWidget);
  });
}
