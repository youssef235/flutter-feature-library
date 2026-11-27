import 'package:app_core/app_core.dart';
import 'package:flutter_test/flutter_test.dart';

class _Ping extends AppEvent {
  const _Ping(this.value);
  final int value;
}

class _Pong extends AppEvent {
  const _Pong();
}

void main() {
  group('EventBus', () {
    test('delivers events to subscribers of their exact type', () async {
      final bus = EventBus();
      final pings = <int>[];
      final subscription = bus.on<_Ping>().listen((e) => pings.add(e.value));

      bus.emit(const _Ping(1));
      bus.emit(const _Pong());
      bus.emit(const _Ping(2));
      await Future<void>.delayed(Duration.zero);

      expect(pings, [1, 2]);
      await subscription.cancel();
      await bus.dispose();
    });

    test(
      'broadcast stream supports multiple independent subscribers',
      () async {
        final bus = EventBus();
        var first = 0;
        var second = 0;
        final subA = bus.on<_Pong>().listen((_) => first++);
        final subB = bus.on<_Pong>().listen((_) => second++);

        bus.emit(const _Pong());
        await Future<void>.delayed(Duration.zero);

        expect(first, 1);
        expect(second, 1);
        await subA.cancel();
        await subB.cancel();
        await bus.dispose();
      },
    );

    test('emit after dispose is a no-op', () async {
      final bus = EventBus();
      await bus.dispose();
      bus.emit(const _Ping(3)); // must not throw
    });
  });
}
