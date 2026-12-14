import 'package:ahead/data/fake/fake_store.dart';
import 'package:ahead/data/fake/noa_scenario.dart';
import 'package:ahead/data/fake/per_account.dart';
import 'package:ahead/domain/core/domain_error.dart';
import 'package:ahead/domain/core/result.dart';
import 'package:ahead/domain/core/snapshot.dart';
import 'package:ahead/domain/models/connection.dart';
import 'package:ahead/domain/repositories/connections_repository.dart';

/// Fake [ConnectionsRepository] reproducing US-1 without any real Moodle.
///
/// Demo inputs for the Moodle token field:
/// * [validDemoInput]: valid, returns Noa's two courses (US-1 normal)
/// * [noCoursesDemoInput]: valid, but no active courses (US-1 edge)
/// * anything else: invalid or expired token (US-1 error); nothing is saved
///
/// **Security:** like the real implementation, this fake never stores the
/// pasted token. It only remembers which course options were offered.
class FakeConnectionsRepository implements ConnectionsRepository {
  FakeConnectionsRepository({
    DateTime Function()? clock,
    Duration latency = Duration.zero,
    this.calendarConsentGiven = true,
    FakeStore? store,
    String? Function()? accountId,
  }) : _ownsStore = store == null,
       _store = store ?? FakeStore(clock: clock, latency: latency),
       _account = PerAccount(_MoodleState.new, accountId: accountId);

  static const String validDemoInput = 'noa-ok';
  static const String noCoursesDemoInput = 'noa-empty';

  final FakeStore _store;
  final bool _ownsStore;
  final PerAccount<_MoodleState> _account;

  _MoodleState get _state => _account.current;

  /// False simulates the user cancelling the calendar consent screen.
  final bool calendarConsentGiven;

  /// Moodle course ids the student imported (for tests and demos).
  List<String> get importedCourseIds =>
      List.unmodifiable(_state.importedCourseIds);

  /// True while Moodle is connected (read by the other fakes).
  bool get isMoodleConnected =>
      _state.connections.containsKey(ConnectionType.moodle);

  /// Removes every connection of the account (used by the fake "delete all
  /// data").
  void clearAll() {
    _account.clearCurrent();
    _store.notify();
  }

  @override
  Stream<Snapshot<List<Connection>>> watchConnections() => _store.watch(() {
    final sync = SyncInfo(lastUpdated: _store.clock());
    final list = _state.connections.values.toList(growable: false);
    return list.isEmpty ? Empty(sync: sync) : Ready(list, sync: sync);
  });

  @override
  Future<Result<List<MoodleCourseOption>>> connectMoodle(String token) async {
    await _store.delay();
    switch (token.trim()) {
      case validDemoInput:
        final options = [
          for (final c in NoaScenario.courses)
            MoodleCourseOption(moodleId: c.moodleId, name: c.name),
        ];
        _state.offered = options;
        return Ok(options);
      case noCoursesDemoInput:
        _state.offered = const [];
        return const Ok([]);
      default:
        _state.offered = null;
        return const Err(DomainError(DomainErrorKind.invalidMoodleToken));
    }
  }

  @override
  Future<Result<void>> importCourses(List<String> moodleCourseIds) async {
    await _store.delay();
    final offered = _state.offered;
    if (offered == null) {
      return const Err(DomainError(DomainErrorKind.invalidMoodleToken));
    }
    final allowed = offered.map((o) => o.moodleId).toSet();
    if (!moodleCourseIds.every(allowed.contains)) {
      return const Err(DomainError(DomainErrorKind.permissionDenied));
    }
    _state.importedCourseIds = List.of(moodleCourseIds);
    _upsert(ConnectionType.moodle);
    return const Ok(null);
  }

  @override
  Future<Result<void>> connectCalendar() async {
    await _store.delay();
    if (!calendarConsentGiven) {
      return const Err(DomainError(DomainErrorKind.cancelled));
    }
    _upsert(ConnectionType.calendar);
    return const Ok(null);
  }

  @override
  Future<Result<void>> disconnect(ConnectionType type) async {
    await _store.delay();
    _state.connections.remove(type);
    if (type == ConnectionType.moodle) {
      _state.offered = null;
      _state.importedCourseIds = const [];
    }
    _store.notify();
    return const Ok(null);
  }

  Future<void> dispose() async {
    if (_ownsStore) await _store.dispose();
  }

  void _upsert(ConnectionType type) {
    _state.connections[type] = Connection(
      id: 'connection-${type.name}',
      userId: NoaScenario.userId,
      type: type,
      status: ConnectionStatus.connected,
      lastSync: _store.clock(),
    );
    _store.notify();
  }
}

/// One account's connections.
class _MoodleState {
  final Map<ConnectionType, Connection> connections = {};

  /// The courses offered by the last accepted token. Never the token itself.
  List<MoodleCourseOption>? offered;
  List<String> importedCourseIds = const [];
}
