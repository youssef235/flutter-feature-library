import 'dart:async';

import 'package:web/web.dart' as web;

/// True when the window lost focus INTO Google's own button frame - that is a
/// press on it - and false on every `focus` (the page is back).
///
/// A bare `blur` is not a press: clicking another window, pressing the Windows
/// key or opening the start menu all blur the page without anyone touching the
/// Google button. Treating those as "the chooser opened" put the button into
/// its loading state on every unrelated interaction.
Stream<bool> chooserFocus() {
  final blurred = web.EventStreamProvider<web.Event>(
    'blur',
  ).forTarget(web.window);
  final focused = web.EventStreamProvider<web.Event>(
    'focus',
  ).forTarget(web.window);
  return Stream<bool>.multi((controller) {
    final subs = <StreamSubscription<web.Event>>[
      blurred.listen((_) {
        if (_focusWentToGoogle()) controller.add(true);
      }),
      focused.listen((_) => controller.add(false)),
    ];
    controller.onCancel = () async {
      for (final sub in subs) {
        await sub.cancel();
      }
    };
  });
}

/// The button Google draws is a cross-origin frame the page cannot see inside,
/// so the only sign that it was pressed is the focus landing on that frame.
bool _focusWentToGoogle() {
  final active = web.document.activeElement;
  if (active == null) return false;
  if (active.tagName.toUpperCase() != 'IFRAME') return false;
  final frame = active as web.HTMLIFrameElement;
  return frame.src.contains('accounts.google.com');
}
