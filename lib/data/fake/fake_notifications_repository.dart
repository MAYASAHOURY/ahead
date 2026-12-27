import 'package:ahead/data/fake/fake_practice_repository.dart';
import 'package:ahead/data/fake/fake_store.dart';
import 'package:ahead/data/fake/noa_scenario.dart';
import 'package:ahead/data/fake/per_account.dart';
import 'package:ahead/domain/core/domain_error.dart';
import 'package:ahead/domain/core/result.dart';
import 'package:ahead/domain/core/snapshot.dart';
import 'package:ahead/domain/models/app_notification.dart';
import 'package:ahead/domain/models/practice.dart';
import 'package:ahead/domain/repositories/notifications_repository.dart';

/// Fake [NotificationsRepository] (S-6). **Mock only:** notifications are
/// built in memory from the Noa scenario and the demo explanations; there
/// is no FCM and no system notification.
///
/// Lists the scenario's notifications (a moved deadline, a ready summary)
/// plus one "explanation ready" per lecture that has a ready explanation
/// (US-5), read from [practice].
class FakeNotificationsRepository implements NotificationsRepository {
  FakeNotificationsRepository({
    this.practice,
    DateTime Function()? clock,
    Duration latency = Duration.zero,
    FakeStore? store,
    String? Function()? accountId,
  }) : _ownsStore = store == null,
       _store = store ?? FakeStore(clock: clock, latency: latency),
       _accountId = accountId {
    _read = PerAccount(
      () => {
        for (final n in NoaScenario(_store.clock()).notifications)
          if (n.read) n.id,
      },
      accountId: accountId,
    );
  }

  final FakePracticeRepository? practice;
  final FakeStore _store;
  final bool _ownsStore;
  final String? Function()? _accountId;

  /// Ids the account has read.
  late final PerAccount<Set<String>> _read;

  String get _owner => _accountId?.call() ?? NoaScenario.userId;

  static String explanationReadyIdOf(String lectureId) =>
      'notification-explanation-$lectureId';

  /// Every notification of the signed-in account, newest first.
  List<AppNotification> get _all {
    final scenario = NoaScenario(_store.clock());
    final read = _read.current;
    final list = <AppNotification>[
      for (final n in scenario.notifications)
        AppNotification(
          id: n.id,
          userId: _owner,
          type: n.type,
          text: n.text,
          read: read.contains(n.id),
          createdAt: n.createdAt,
          targetId: n.targetId,
        ),
    ];

    // One "explanation ready" per lecture, dated by its latest ready mark.
    final latestByLecture = <String, DateTime>{};
    for (final item in practice?.readyItems ?? const <ExplanationItem>[]) {
      final at = item.mark.markedAt;
      final seen = latestByLecture[item.mark.lectureId];
      if (seen == null || at.isAfter(seen)) {
        latestByLecture[item.mark.lectureId] = at;
      }
    }
    for (final entry in latestByLecture.entries) {
      final lecture = scenario.lectures.firstWhere((l) => l.id == entry.key);
      final id = explanationReadyIdOf(entry.key);
      list.add(
        AppNotification(
          id: id,
          userId: _owner,
          type: NotificationType.explanationReady,
          text:
              '${NoaScenario.courseName(lecture.courseId)} · '
              'הרצאה ${lecture.number}',
          read: read.contains(id),
          createdAt: entry.value,
          targetId: entry.key,
        ),
      );
    }
    return list..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  @override
  Stream<Snapshot<List<AppNotification>>> watchNotifications() =>
      _store.watch(() {
        final list = _all;
        final sync = SyncInfo(lastUpdated: _store.clock());
        return list.isEmpty ? Empty(sync: sync) : Ready(list, sync: sync);
      });

  @override
  Stream<int> watchUnreadCount() => watchNotifications()
      .where((s) => s is! Loading<List<AppNotification>>)
      .map(
        (s) => switch (s) {
          Ready(:final data) => data.where((n) => !n.read).length,
          _ => 0,
        },
      );

  @override
  Future<Result<void>> markRead(String id) async {
    if (!_all.any((n) => n.id == id)) {
      return const Err(DomainError(DomainErrorKind.notFound));
    }
    _read.current.add(id);
    _store.notify();
    return const Ok(null);
  }

  @override
  Future<Result<void>> markAllRead() async {
    _read.current.addAll(_all.map((n) => n.id));
    _store.notify();
    return const Ok(null);
  }

  /// Clears the account's read state (used by the fake "delete all data").
  void clearAll() {
    _read.clearCurrent();
    _store.notify();
  }

  Future<void> dispose() async {
    if (_ownsStore) await _store.dispose();
  }
}
