import 'dart:async';

/// Broadcasts app resume events to active presentation controllers.
abstract final class AppResumeSignal {
  static final StreamController<void> _events =
      StreamController<void>.broadcast();

  static Stream<void> get events => _events.stream;

  static void notifyResumed() => _events.add(null);
}
