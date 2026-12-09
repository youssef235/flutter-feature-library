import 'package:material_ui/material_ui.dart';

/// How a screen asks for the newest data.
///
/// Two things make a screen stale. The app's shell keeps every tab alive, so
/// coming back to a tab shows whatever it loaded the first time; and the app
/// can sit in the background for hours. [ScreenActivity] carries the first,
/// [AppRefresh.resumed] the second, and [RefreshOnShow] wires both to one
/// callback.
final class AppRefresh {
  AppRefresh._();

  /// Bumped once each time the app comes back to the foreground.
  static final ValueNotifier<int> resumed = ValueNotifier<int>(0);

  static bool _installed = false;

  /// Watches the app's lifecycle; safe to call more than once.
  static void install() {
    if (_installed) return;
    _installed = true;
    WidgetsBinding.instance.addObserver(_Lifecycle());
  }

  /// Pretends the app came back to the foreground (tests, and hosts that
  /// restore a session without a lifecycle event).
  static void markResumed() => resumed.value++;
}

final class _Lifecycle with WidgetsBindingObserver {
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) AppRefresh.markResumed();
  }
}

/// Tells a screen whether the tab it lives in is the one on screen. A screen
/// outside any shell reads `true`, so it refreshes on resume like any other.
class ScreenActivity extends InheritedWidget {
  const ScreenActivity({super.key, required this.active, required super.child});

  final bool active;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ScreenActivity>()?.active ??
      true;

  @override
  bool updateShouldNotify(ScreenActivity oldWidget) =>
      oldWidget.active != active;
}

/// Runs [onRefresh] when the screen becomes visible again: its tab came to
/// the front, or the app returned from the background. Never on the first
/// build, because the screen loads itself then.
class RefreshOnShow extends StatefulWidget {
  const RefreshOnShow({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  State<RefreshOnShow> createState() => _RefreshOnShowState();
}

class _RefreshOnShowState extends State<RefreshOnShow> {
  bool? _active;

  /// Whether this screen's own route is the one in front. A pushed screen
  /// (a listing, a product, a detail) comes back to the front when the page
  /// above it closes, and that is when it must re-read.
  bool? _routeCurrent;

  @override
  void initState() {
    super.initState();
    AppRefresh.resumed.addListener(_run);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = ScreenActivity.of(context);
    final was = _active;
    _active = active;
    final current = ModalRoute.of(context)?.isCurrent ?? true;
    final wasCurrent = _routeCurrent;
    _routeCurrent = current;
    if ((was == false && active) || (wasCurrent == false && current)) _run();
  }

  @override
  void dispose() {
    AppRefresh.resumed.removeListener(_run);
    super.dispose();
  }

  void _run() {
    if (!mounted || _active == false) return;
    widget.onRefresh();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

/// Pull-to-refresh around a screen's scrollable, in the app's own colours.
/// [onRefresh] must complete when the list holds the newest data, so the
/// spinner leaves at the right moment.
class PullToRefresh extends StatelessWidget {
  const PullToRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.color,
    this.backgroundColor,
  });

  final Future<void> Function() onRefresh;
  final Widget child;
  final Color? color;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      color: color,
      backgroundColor: backgroundColor,
      child: child,
    );
  }
}

/// A screen that keeps itself current: it pulls its own newest data down
/// (the customer's drag), and it re-reads when its tab comes back to the
/// front or the app returns from the background.
///
/// Wrap the screen's body, not its scrollable: the indicator hears the
/// scroll notifications of whatever scrollable lives inside.
class ScreenRefresh extends StatelessWidget {
  const ScreenRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
    this.color,
    this.backgroundColor,
  });

  final Future<void> Function() onRefresh;
  final Widget child;
  final Color? color;
  final Color? backgroundColor;

  @override
  Widget build(BuildContext context) {
    return RefreshOnShow(
      onRefresh: onRefresh,
      child: RefreshIndicator(
        onRefresh: onRefresh,
        color: color,
        backgroundColor: backgroundColor,
        child: child,
      ),
    );
  }
}
