import 'package:flutter/widgets.dart';

/// Tells a screen that the host already draws the app's bottom navigation
/// around it (the preview shell), so the screen must not draw its own.
class EmbeddedInShell extends InheritedWidget {
  const EmbeddedInShell({super.key, required super.child});

  static bool of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<EmbeddedInShell>() != null;

  @override
  bool updateShouldNotify(EmbeddedInShell oldWidget) => false;
}
