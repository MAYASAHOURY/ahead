import 'package:ahead/data/fake/fake_assignments_repository.dart';
import 'package:ahead/data/fake/fake_auth_repository.dart';
import 'package:ahead/data/fake/fake_connections_repository.dart';
import 'package:ahead/data/fake/fake_lecture_mode_repository.dart';
import 'package:ahead/data/fake/fake_notifications_repository.dart';
import 'package:ahead/data/fake/fake_practice_repository.dart';
import 'package:ahead/data/fake/fake_lectures_repository.dart';
import 'package:ahead/data/fake/fake_store.dart';
import 'package:ahead/domain/core/domain_error.dart';
import 'package:ahead/domain/core/result.dart';
import 'package:ahead/domain/core/snapshot.dart';
import 'package:ahead/domain/models/app_user.dart';
import 'package:ahead/domain/repositories/settings_repository.dart';

/// Fake [SettingsRepository] (FR-15, FR-17, US-7).
///
/// **Demo only:** [deleteAllData] clears the in-memory demo data of this app
/// session (account, connections, marks, ratings). There is no server, so the PRD's
/// server-side deletion and its 24-hour guarantee (NFR-6) are **not**
/// implemented here.
class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository({
    required this.auth,
    this.connections,
    this.assignments,
    this.lectures,
    this.lectureMode,
    this.practice,
    this.notifications,
    this.offline = false,
    DateTime Function()? clock,
    Duration latency = Duration.zero,
    FakeStore? store,
  }) : _ownsStore = store == null,
       _store = store ?? FakeStore(clock: clock, latency: latency);

  final FakeAuthRepository auth;
  final FakeConnectionsRepository? connections;
  final FakeAssignmentsRepository? assignments;
  final FakeLecturesRepository? lectures;
  final FakeLectureModeRepository? lectureMode;
  final FakePracticeRepository? practice;
  final FakeNotificationsRepository? notifications;

  /// Simulates no connection (US-7 error: deletion can't complete now).
  bool offline;

  final FakeStore _store;
  final bool _ownsStore;

  @override
  Stream<Snapshot<UserSettings>> watchSettings() => _store.watch(() {
    final user = auth.currentUser;
    if (user == null) {
      return const Failed(DomainError(DomainErrorKind.permissionDenied));
    }
    return Ready(user.settings, sync: SyncInfo(lastUpdated: _store.clock()));
  });

  @override
  Future<Result<void>> updateSettings(UserSettings settings) async {
    await _store.delay();
    if (auth.currentUser == null) {
      return const Err(DomainError(DomainErrorKind.permissionDenied));
    }
    if (offline) return const Err(DomainError(DomainErrorKind.network));
    auth.updateCurrentSettings(settings);
    _store.notify();
    return const Ok(null);
  }

  @override
  Future<Result<void>> deleteAllData() async {
    await _store.delay();
    if (auth.currentUser == null) {
      return const Err(DomainError(DomainErrorKind.permissionDenied));
    }
    if (offline) return const Err(DomainError(DomainErrorKind.network));
    connections?.clearAll();
    assignments?.clearAll();
    lectures?.clearAll();
    lectureMode?.clearAll();
    practice?.clearAll();
    notifications?.clearAll();
    await auth.deleteCurrentAccount();
    _store.notify();
    return const Ok(null);
  }

  Future<void> dispose() async {
    if (_ownsStore) await _store.dispose();
  }
}
