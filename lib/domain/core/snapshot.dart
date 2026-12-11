import 'package:ahead/domain/core/domain_error.dart';

/// When data was last synced and whether the device is offline (NFR-13).
///
/// The UI shows "אין חיבור · עודכן לאחרונה ב-HH:MM" when [isOffline] is true.
final class SyncInfo {
  const SyncInfo({required this.lastUpdated, this.isOffline = false});

  /// Last successful sync with the backend.
  final DateTime lastUpdated;

  /// True when the data comes from the on-device cache because there is no
  /// connection.
  final bool isOffline;

  @override
  bool operator ==(Object other) =>
      other is SyncInfo &&
      other.lastUpdated == lastUpdated &&
      other.isOffline == isOffline;

  @override
  int get hashCode => Object.hash(lastUpdated, isOffline);

  @override
  String toString() =>
      'SyncInfo(lastUpdated: $lastUpdated, isOffline: $isOffline)';
}

/// The state of a piece of data the UI watches. Every screen handles all four
/// cases explicitly (US-2 normal / error / edge cases):
///
/// * [Loading]: nothing to show yet.
/// * [Ready]: data is available. If `sync.isOffline` is true it is cached data.
/// * [Empty]: loaded successfully, but there is nothing to show.
/// * [Failed]: loading failed and there is no cached data.
sealed class Snapshot<T> {
  const Snapshot();
}

final class Loading<T> extends Snapshot<T> {
  const Loading();

  @override
  bool operator ==(Object other) => other is Loading<T>;

  @override
  int get hashCode => (Loading<T>).hashCode;

  @override
  String toString() => 'Loading<$T>()';
}

final class Ready<T> extends Snapshot<T> {
  const Ready(this.data, {required this.sync});

  final T data;
  final SyncInfo sync;

  @override
  bool operator ==(Object other) =>
      other is Ready<T> && other.data == data && other.sync == sync;

  @override
  int get hashCode => Object.hash(data, sync);

  @override
  String toString() => 'Ready<$T>($data, $sync)';
}

final class Empty<T> extends Snapshot<T> {
  const Empty({required this.sync});

  final SyncInfo sync;

  @override
  bool operator ==(Object other) => other is Empty<T> && other.sync == sync;

  @override
  int get hashCode => sync.hashCode;

  @override
  String toString() => 'Empty<$T>($sync)';
}

final class Failed<T> extends Snapshot<T> {
  const Failed(this.error);

  final DomainError error;

  @override
  bool operator ==(Object other) => other is Failed<T> && other.error == error;

  @override
  int get hashCode => error.hashCode;

  @override
  String toString() => 'Failed<$T>($error)';
}
