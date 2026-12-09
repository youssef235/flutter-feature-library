import 'dart:async';

import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

/// A screen that counts how often it was asked for newer data.
class _Counter {
  int runs = 0;
  Future<void> call() async => runs++;
}

Widget _app({required bool active, required Future<void> Function() onRefresh}) {
  return MaterialApp(
    home: ScreenActivity(
      active: active,
      child: RefreshOnShow(onRefresh: onRefresh, child: const SizedBox()),
    ),
  );
}

void main() {
  group('RefreshOnShow', () {
    testWidgets('does not fire on the first build: the screen loads itself', (
      tester,
    ) async {
      final counter = _Counter();
      await tester.pumpWidget(_app(active: true, onRefresh: counter.call));
      await tester.pump();
      expect(counter.runs, 0);
    });

    testWidgets('fires when its tab comes back to the front', (tester) async {
      final counter = _Counter();
      await tester.pumpWidget(_app(active: false, onRefresh: counter.call));
      await tester.pump();
      expect(counter.runs, 0);

      await tester.pumpWidget(_app(active: true, onRefresh: counter.call));
      await tester.pump();
      expect(counter.runs, 1);
    });

    testWidgets('fires when the app returns from the background', (
      tester,
    ) async {
      final counter = _Counter();
      await tester.pumpWidget(_app(active: true, onRefresh: counter.call));
      await tester.pump();

      AppRefresh.markResumed();
      await tester.pump();
      expect(counter.runs, 1);
    });

    testWidgets('fires when a page pushed on top of it closes', (tester) async {
      final counter = _Counter();
      final navigator = GlobalKey<NavigatorState>();
      await tester.pumpWidget(
        MaterialApp(
          navigatorKey: navigator,
          home: RefreshOnShow(onRefresh: counter.call, child: const SizedBox()),
        ),
      );
      await tester.pump();
      expect(counter.runs, 0);

      unawaited(
        navigator.currentState!.push(
          MaterialPageRoute<void>(builder: (_) => const SizedBox()),
        ),
      );
      await tester.pumpAndSettle();
      expect(counter.runs, 0);

      navigator.currentState!.pop();
      await tester.pumpAndSettle();
      expect(counter.runs, 1);
    });

    testWidgets('a tab that is not on screen ignores the resume', (
      tester,
    ) async {
      final counter = _Counter();
      await tester.pumpWidget(_app(active: false, onRefresh: counter.call));
      await tester.pump();

      AppRefresh.markResumed();
      await tester.pump();
      expect(counter.runs, 0);
    });
  });
}
