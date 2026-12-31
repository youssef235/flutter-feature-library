/// A debug error names the route it happened on.
///
/// In release an error thrown by a tap handler or a route builder is
/// swallowed: the screen stays as it was and nothing says why. The console
/// line is the only thing that makes such a failure explain itself, so the
/// route has to be in it.
library;

import 'package:banna_app/debug_error_log.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a caught error names the route it happened on', () {
    final previousOnError = FlutterError.onError;
    final previousPrint = debugPrint;
    addTearDown(() {
      FlutterError.onError = previousOnError;
      debugPrint = previousPrint;
      RouteWatch.current = null;
    });

    final lines = <String>[];
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null) lines.add(message);
    };

    RouteWatch.current = '/store-cart';
    installDebugErrorLog();
    FlutterError.reportError(
      FlutterErrorDetails(exception: StateError('the cart builder threw')),
    );

    final out = lines.join('\n');
    expect(out, contains('/store-cart'), reason: 'no route in: $out');
    expect(out, contains('the cart builder threw'), reason: 'no error in: $out');
  });
}
