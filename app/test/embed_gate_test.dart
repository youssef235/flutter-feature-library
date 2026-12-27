import 'package:app_core/app_core.dart';
import 'package:banna_app/shell/embed_host.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget host(Future<void> Function() start, List<String> events) =>
      MaterialApp(
        home: EmbedGate(
          start: start,
          onEvent: events.add,
          builder: (_) => const Text('the preview'),
        ),
      );

  testWidgets('shows loading, then the preview and tells the parent ready', (
    t,
  ) async {
    final events = <String>[];
    var started = 0;
    await t.pumpWidget(
      host(() async {
        started++;
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }, events),
    );
    expect(find.byKey(const Key('embed.loading')), findsOneWidget);
    expect(find.text('the preview'), findsNothing);
    await t.pump(const Duration(milliseconds: 300));
    expect(find.text('the preview'), findsOneWidget);
    expect(started, 1, reason: 'one session for the visit');
    expect(events, ['ready']);
  });

  testWidgets('a failed session shows an honest Arabic message, never the '
      'template', (t) async {
    final events = <String>[];
    await t.pumpWidget(
      host(() async => throw const ApiException('x', statusCode: 500), events),
    );
    await t.pump();
    expect(find.byKey(const Key('embed.failed')), findsOneWidget);
    expect(find.text('تعذّر تحميل المعاينة'), findsOneWidget);
    expect(find.text('السيرفر بيرجّع خطأ (رمز 500)'), findsOneWidget);
    expect(find.byKey(const Key('embed.retry')), findsOneWidget);
    expect(find.text('the preview'), findsNothing, reason: 'no silent demo');
    expect(events, ['failed']);
  });

  testWidgets('a 401 shows the reason and signs nobody out', (t) async {
    await t.pumpWidget(
      host(() async => throw const ApiException('x', statusCode: 401), []),
    );
    await t.pump();
    expect(find.textContaining('رمز 401'), findsOneWidget);
  });

  testWidgets('retry starts a new session and then shows the preview', (
    t,
  ) async {
    final events = <String>[];
    var calls = 0;
    await t.pumpWidget(
      host(() async {
        calls++;
        if (calls == 1) throw const ApiException('x');
      }, events),
    );
    await t.pump();
    expect(find.byKey(const Key('embed.failed')), findsOneWidget);
    expect(find.text('لا يوجد اتصال بالسيرفر'), findsOneWidget);
    await t.tap(find.byKey(const Key('embed.retry')));
    await t.pump();
    await t.pump();
    expect(calls, 2);
    expect(find.text('the preview'), findsOneWidget);
    expect(events, ['failed', 'ready']);
  });

  testWidgets('a slow session says so after five seconds, then opens', (
    t,
  ) async {
    final events = <String>[];
    await t.pumpWidget(
      host(() => Future<void>.delayed(const Duration(seconds: 12)), events),
    );
    expect(find.byKey(const Key('embed.loading')), findsOneWidget);
    expect(find.byKey(const Key('embed.slow')), findsNothing);
    await t.pump(const Duration(seconds: 6));
    expect(find.byKey(const Key('embed.slow')), findsOneWidget);
    await t.pump(const Duration(seconds: 7));
    await t.pump();
    expect(find.text('the preview'), findsOneWidget);
    expect(events, ['ready']);
  });

  testWidgets('the rejected page builds nothing but a short message', (
    t,
  ) async {
    await t.pumpWidget(const EmbedRejectedApp());
    expect(find.byKey(const Key('embed.rejected')), findsOneWidget);
  });
}
