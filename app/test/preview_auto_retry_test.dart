import 'package:banna_app/shell/inline_preview.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// A preview that cannot load is a preview whose API is not answering (a
/// restarting server, most often). The panel retries on its own first, and
/// only after those attempts does it say anything the owner has to act on.
void main() {
  late List<int> attempts;
  late void Function(String) emit;

  Future<void> pumpPanel(WidgetTester t) async {
    t.view.physicalSize = const Size(420, 900);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.reset);
    PreviewHost.frameBuilder = (ctx, id, attempt, onEvent) {
      attempts.add(attempt);
      emit = onEvent;
      return Container(
        key: Key('fake.preview.$attempt'),
        color: const Color(0xFFFFFFFF),
      );
    };
    addTearDown(() {
      PreviewHost.frameBuilder = null;
      PreviewHost.loadTimeout = const Duration(seconds: 25);
      PreviewHost.autoRetryDelays = const [
        Duration(seconds: 1),
        Duration(seconds: 2),
        Duration(seconds: 4),
        Duration(seconds: 6),
      ];
    });
    await t.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: SizedBox(
            height: 800,
            child: EmbeddedPreviewPanel(templateId: 'store'),
          ),
        ),
      ),
    );
    await t.pump();
  }

  testWidgets('a preview that never answers retries itself, not the owner', (
    t,
  ) async {
    attempts = [];
    PreviewHost.loadTimeout = const Duration(milliseconds: 50);
    PreviewHost.autoRetryDelays = const [
      Duration(milliseconds: 10),
      Duration(milliseconds: 10),
      Duration(milliseconds: 10),
    ];
    await pumpPanel(t);

    // While the retries are still running there is nothing to press.
    await t.pump(const Duration(milliseconds: 60));
    expect(find.byKey(const Key('preview.retry')), findsNothing);

    // The retries run by themselves and make new frames.
    for (var i = 0; i < 30; i++) {
      await t.pump(const Duration(milliseconds: 100));
      if (find.byKey(const Key('preview.failed')).evaluate().isNotEmpty) break;
    }
    expect(attempts.length, greaterThan(1), reason: 'it retried on its own');

    // Only when every attempt is spent does the message appear, with a reason
    // that can be read rather than a row of bars.
    expect(find.byKey(const Key('preview.failed')), findsOneWidget);
    expect(find.byKey(const Key('preview.failed.reason')), findsOneWidget);
    expect(find.textContaining('جلسة التطبيق'), findsOneWidget);
    expect(find.byKey(const Key('preview.retry')), findsOneWidget);
  });

  testWidgets('a frame that reports failure is retried before it is shown', (
    t,
  ) async {
    attempts = [];
    PreviewHost.autoRetryDelays = const [
      Duration(milliseconds: 10),
      Duration(milliseconds: 10),
    ];
    await pumpPanel(t);
    expect(attempts.length, 1);

    final before = attempts.length;
    emit('failed');
    await t.pump();
    expect(find.byKey(const Key('preview.failed')), findsNothing);
    await t.pump(const Duration(milliseconds: 20));
    expect(
      attempts.length,
      greaterThan(before),
      reason: 'the panel tried again on its own',
    );

    // The second frame says it is ready: the owner never sees an error.
    emit('ready');
    await t.pump();
    expect(find.byKey(const Key('preview.failed')), findsNothing);
    expect(find.byKey(const Key('preview.retry')), findsNothing);
  });
}
