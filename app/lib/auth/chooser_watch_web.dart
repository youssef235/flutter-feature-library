import 'dart:async';

import 'package:web/web.dart' as web;

/// True on every `blur` of the window (the account chooser took the focus)
/// and false on every `focus` (it is back).
Stream<bool> chooserFocus() {
  final blurred = web.EventStreamProvider<web.Event>(
    'blur',
  ).forTarget(web.window);
  final focused = web.EventStreamProvider<web.Event>(
    'focus',
  ).forTarget(web.window);
  return Stream<bool>.multi((controller) {
    final subs = <StreamSubscription<web.Event>>[
      blurred.listen((_) => controller.add(true)),
      focused.listen((_) => controller.add(false)),
    ];
    controller.onCancel = () async {
      for (final sub in subs) {
        await sub.cancel();
      }
    };
  });
}
