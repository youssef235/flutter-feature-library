import 'dart:async';

/// Base type for every event that crosses a feature boundary.
///
/// A feature declares its outgoing events in its public API and subclasses
/// [AppEvent]; other features subscribe through the bus and never import the
/// emitting feature's implementation.
abstract class AppEvent {
  const AppEvent();
}

/// In-memory publish/subscribe bus shared by every feature in a host app.
///
/// One bus per app, created by the host and handed to each [FeatureModule]
/// through `FeatureContext`.
final class EventBus {
  final StreamController<AppEvent> _controller =
      StreamController<AppEvent>.broadcast();

  /// Emits [event] to all current and future subscribers of its type.
  void emit(AppEvent event) {
    if (!_controller.isClosed) _controller.add(event);
  }

  /// Streams only events of type [T].
  Stream<T> on<T extends AppEvent>() =>
      _controller.stream.where((event) => event is T).cast<T>();

  Future<void> dispose() => _controller.close();
}
