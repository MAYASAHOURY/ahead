import 'package:ahead/data/fake/fake_practice_repository.dart';
import 'package:ahead/data/fake/fake_store.dart';
import 'package:ahead/data/fake/noa_scenario.dart';
import 'package:ahead/data/fake/per_account.dart';
import 'package:ahead/domain/core/domain_error.dart';
import 'package:ahead/domain/core/result.dart';
import 'package:ahead/domain/core/snapshot.dart';
import 'package:ahead/domain/models/app_notification.dart';
import 'package:ahead/domain/models/app_user.dart';
import 'package:ahead/domain/models/assignment.dart';
import 'package:ahead/domain/models/practice.dart';
import 'package:ahead/domain/repositories/notifications_repository.dart';

/// Fake [NotificationsRepository] (S-6). **Mock only:** notifications are
/// worked out in memory from the Noa scenario, the student's marks and
/// settings; there is no FCM and no system notification.
///
/// Rules (FR-14, FR-15, FR-16, US-5):
/// * `assignmentDue`: 48 hours and 3 hours before a due date, only for
///   assignments not marked "submitted"; marking one submitted removes its
///   reminders.
/// * `moodleChange`: a moved deadline from (fake) Moodle.
/// * `summaryReady`: a pre-lecture summary is ready.
/// * `explanationReady`: one per lecture, once an explanation of one of its
///   marks is ready. Always on: `UserSettings` has no switch for it yet.
/// * A type switched off in [settings] is not listed and not counted.
/// * Ids are fixed per type, target and threshold, so nothing is listed
///   twice; read state is kept per account.
///
/// The detail line ([AppNotification.text]) is data only (assignment or
/// course, lecture, dates); the UI builds the title from the type.
class FakeNotificationsRepository implements NotificationsRepository {
  FakeNotificationsRepository({
    this.practice,
    this.settings,
    this.submitted,
    this.assignments,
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

  /// The signed-in student's notification settings. Null: all on.
  final UserSettings Function()? settings;

  /// Whether an assignment is marked "submitted". Null: none is.
  final bool Function(String assignmentId)? submitted;

  /// The assignments to remind about. Null: the Noa scenario's. In the
  /// scenario every due date is at least 3 days away, so the demo shows no
  /// reminder; tests pass their own.
  final List<Assignment> Function()? assignments;

  final FakeStore _store;
  final bool _ownsStore;
  final String? Function()? _accountId;

  /// Ids the account has read.
  late final PerAccount<Set<String>> _read;

  String get _owner => _accountId?.call() ?? NoaScenario.userId;

  static String explanationReadyIdOf(String lectureId) =>
      'notification-explanation-$lectureId';
  static String dueIdOf(String assignmentId, int hoursBefore) =>
      'notification-due-${hoursBefore}h-$assignmentId';

  /// Reminder thresholds before a due date (FR-14).
  static const List<int> reminderHours = [48, 3];

  AppNotification _make(
    String id,
    NotificationType type,
    String text,
    DateTime createdAt,
    String targetId,
  ) => AppNotification(
    id: id,
    userId: _owner,
    type: type,
    text: text,
    read: _read.current.contains(id),
    createdAt: createdAt,
    targetId: targetId,
  );

  /// Every listed notification of the signed-in account, newest first.
  List<AppNotification> get _all {
    final scenario = NoaScenario(_store.clock());
    final now = _store.clock();
    final on = settings?.call() ?? const UserSettings();
    final list = <AppNotification>[];

    // Moodle changes and ready summaries come from the (fake) backend.
    for (final n in scenario.notifications) {
      switch (n.type) {
        case NotificationType.moodleChange when on.notifyMoodleChanges:
          final a = scenario.assignments.firstWhere((a) => a.id == n.targetId);
          final before = scenario.assignment2PreviousDueAt;
          list.add(
            _make(
              n.id,
              n.type,
              '${a.title} · ${NoaScenario.courseName(a.courseId)} · '
              '${NoaScenario.ddMM(before)} ← ${NoaScenario.ddMM(a.dueAt)}',
              n.createdAt,
              a.id,
            ),
          );
        case NotificationType.summaryReady when on.notifySummaryReady:
          final l = scenario.lectures.firstWhere((l) => l.id == n.targetId);
          list.add(
            _make(
              n.id,
              n.type,
              '${NoaScenario.courseName(l.courseId)} · הרצאה ${l.number}',
              n.createdAt,
              l.id,
            ),
          );
        default:
          break;
      }
    }

    // Deadline reminders, 48 h and 3 h before (FR-14).
    if (on.notifyAssignments) {
      for (final a in assignments?.call() ?? scenario.assignments) {
        if (!a.dueAt.isAfter(now) || (submitted?.call(a.id) ?? false)) {
          continue;
        }
        for (final hours in reminderHours) {
          final at = a.dueAt.subtract(Duration(hours: hours));
          if (now.isBefore(at)) continue;
          list.add(
            _make(
              dueIdOf(a.id, hours),
              NotificationType.assignmentDue,
              '${a.title} · ${NoaScenario.courseName(a.courseId)}',
              at,
              a.id,
            ),
          );
        }
      }
    }

    // One "explanation ready" per lecture, dated by its latest ready mark
    // (US-5).
    final readyAt = <String, DateTime>{};
    for (final item in practice?.readyItems ?? const <ExplanationItem>[]) {
      final at = item.mark.markedAt;
      final seen = readyAt[item.mark.lectureId];
      if (seen == null || at.isAfter(seen)) {
        readyAt[item.mark.lectureId] = at;
      }
    }
    for (final entry in readyAt.entries) {
      final l = scenario.lectures.firstWhere((l) => l.id == entry.key);
      list.add(
        _make(
          explanationReadyIdOf(entry.key),
          NotificationType.explanationReady,
          '${NoaScenario.courseName(l.courseId)} · הרצאה ${l.number}',
          entry.value,
          entry.key,
        ),
      );
    }

    return list..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  /// The listed notifications that are unread, newest first. Used by the
  /// fake My Day, so its bell and this list agree.
  List<AppNotification> get unread => [
    for (final n in _all)
      if (!n.read) n,
  ];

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
      )
      .distinct();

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
