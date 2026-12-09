import 'dart:async';

import 'package:ahead/domain/core/snapshot.dart';

/// Shared plumbing for the fake repositories: an injectable clock, optional
/// artificial latency, and "watch" streams that emit [Loading] first, then the
/// current state, then the state after every change.
class FakeStore {
  FakeStore({DateTime Function()? clock, this.latency = Duration.zero})
    : clock = clock ?? DateTime.now;

  /// Injectable "now" so tests and demos are deterministic.
  final DateTime Function() clock;

  /// Artificial delay before data appears (lets the UI show loading states).
  final Duration latency;

  final StreamController<void> _changes = StreamController<void>.broadcast();

  /// Emits [Loading], then `read()`, then `read()` after each [notify].
  ///
  /// Built on a [StreamController] (not an `async*` generator) so cancelling
  /// a subscription completes immediately, e.g. when a screen is disposed.
  Stream<Snapshot<T>> watch<T>(Snapshot<T> Function() read) {
    StreamSubscription<void>? changes;
    var cancelled = false;
    late final StreamController<Snapshot<T>> controller;

    void emitCurrent() {
      if (!cancelled) controller.add(read());
    }

    controller = StreamController<Snapshot<T>>(
      onListen: () {
        controller.add(Loading<T>());
        unawaited(
          delay().then((_) {
            if (cancelled) return;
            emitCurrent();
            changes = _changes.stream.listen((_) => emitCurrent());
          }),
        );
      },
      onCancel: () async {
        cancelled = true;
        await changes?.cancel();
        await controller.close();
      },
    );
    return controller.stream;
  }

  /// Signals that fake state changed, so watchers re-read it.
  void notify() => _changes.add(null);

  Future<void> delay() => Future<void>.delayed(latency);

  Future<void> dispose() => _changes.close();
}
