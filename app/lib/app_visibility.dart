import 'package:flutter/widgets.dart';

import 'apps_store.dart';

/// Stops the build poller while the tab is in the background. A dashboard left
/// open all day must not ask the server every four seconds, and the API is
/// somebody's laptop; coming back does one refresh and then carries on.
class AppVisibility extends StatefulWidget {
  const AppVisibility({super.key, required this.child});

  final Widget child;

  @override
  State<AppVisibility> createState() => _AppVisibilityState();
}

class _AppVisibilityState extends State<AppVisibility>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // resumed is the only state where the tab is on screen and focused;
    // inactive (a dialog, another window), hidden and paused all mean nobody
    // is looking at the numbers.
    AppsStore.instance.setVisible(state == AppLifecycleState.resumed);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
