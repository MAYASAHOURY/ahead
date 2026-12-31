import 'package:ahead/data/fake/fake_store.dart';
import 'package:ahead/data/fake/fake_assignments_repository.dart';
import 'package:ahead/data/fake/noa_scenario.dart';
import 'package:ahead/domain/core/domain_error.dart';
import 'package:ahead/domain/core/result.dart';
import 'package:ahead/domain/core/snapshot.dart';
import 'package:ahead/domain/models/app_notification.dart';
import 'package:ahead/domain/models/assignment.dart';
import 'package:ahead/domain/models/lecture.dart';
import 'package:ahead/domain/models/lecture_summary.dart';
import 'package:ahead/domain/models/my_day.dart';
import 'package:ahead/domain/repositories/my_day_repository.dart';

/// Which US-2 case the fake My Day shows.
enum FakeMyDayMode {
  /// US-2 normal: lectures today, assignments this week, a change banner.
  normal,

  /// US-2 edge: no lectures today and nothing due this week.
  emptyDay,

  /// US-2 error: no connection, so cached data + "last updated HH:MM".
  offline,

  /// No connection and nothing cached.
  failure,
}

/// Fake [MyDayRepository] built from the [NoaScenario]. Switch [mode] at any
/// time (e.g. from a debug menu or a widget test) with [setMode].
class FakeMyDayRepository implements MyDayRepository {
  FakeMyDayRepository({
    FakeMyDayMode mode = FakeMyDayMode.normal,
    DateTime Function()? clock,
    Duration latency = Duration.zero,
    this.notificationsEnabled = true,
    FakeStore? store,
    this.submitted,
    this.unreadNotifications,
  }) : _mode = mode,
       _ownsStore = store == null,
       _store = store ?? FakeStore(clock: clock, latency: latency) {
    _lastSynced = _store.clock();
  }

  final FakeStore _store;
  final bool _ownsStore;
  FakeMyDayMode _mode;

  /// Reads the student's "submitted" marks (e.g. from
  /// `FakeAssignmentsRepository.isSubmitted`). Null: nothing is submitted.
  final bool Function(String assignmentId)? submitted;

  /// The unread notifications to count on My Day (e.g. from
  /// `FakeNotificationsRepository.unread`), so the bell and the
  /// notifications center agree. Null: the scenario's unread notifications.
  final List<AppNotification> Function()? unreadNotifications;
  late DateTime _lastSynced;

  /// Simulates the OS notification permission (US-6 "התראות כבויות" banner).
  final bool notificationsEnabled;

  FakeMyDayMode get mode => _mode;

  void setMode(FakeMyDayMode mode) {
    _mode = mode;
    _store.notify();
  }

  @override
  Stream<Snapshot<MyDay>> watchMyDay() => _store.watch(_read);

  @override
  Future<Result<void>> refresh() async {
    await _store.delay();
    if (_mode == FakeMyDayMode.offline || _mode == FakeMyDayMode.failure) {
      return const Err(DomainError(DomainErrorKind.network));
    }
    _lastSynced = _store.clock();
    _store.notify();
    return const Ok(null);
  }

  Future<void> dispose() async {
    if (_ownsStore) await _store.dispose();
  }

  Snapshot<MyDay> _read() {
    final now = _store.clock();
    final scenario = NoaScenario(now);
    switch (_mode) {
      case FakeMyDayMode.failure:
        return const Failed(DomainError(DomainErrorKind.network));
      case FakeMyDayMode.offline:
        return Ready(
          _buildMyDay(scenario, emptyDay: false),
          sync: SyncInfo(lastUpdated: scenario.lastSyncedAt, isOffline: true),
        );
      case FakeMyDayMode.emptyDay:
        return Ready(
          _buildMyDay(scenario, emptyDay: true),
          sync: SyncInfo(lastUpdated: _lastSynced),
        );
      case FakeMyDayMode.normal:
        return Ready(
          _buildMyDay(scenario, emptyDay: false),
          sync: SyncInfo(lastUpdated: _lastSynced),
        );
    }
  }

  MyDay _buildMyDay(NoaScenario s, {required bool emptyDay}) {
    final now = s.now;
    final today = DateTime(now.year, now.month, now.day);
    final summaries = s.summaries;

    LectureCard card(Lecture lecture) => LectureCard(
      lecture: lecture,
      courseName: NoaScenario.courseName(lecture.courseId),
      summaryStatus: summaries[lecture.id]?.status ?? SummaryStatus.preparing,
    );

    // Same items as the Assignments fake, incl. the moved deadline (v0.2).
    final items = {
      for (final i in noaAssignmentItems(s, submitted: submitted))
        i.assignment.id: i,
    };
    AssignmentItem item(Assignment assignment) => items[assignment.id]!;

    if (emptyDay) {
      return MyDay(
        date: today,
        todayLectures: const [],
        upcomingAssignments: const [],
        nextAssignment: item(s.finalProject),
        newNotifications: const [],
        notificationsEnabled: notificationsEnabled,
      );
    }

    final upcoming = s.lectures
        .where((l) => (l.end ?? l.start).isAfter(now))
        .toList(growable: false);
    final todayLectures = s.lectures
        .where(
          (l) =>
              l.start.year == today.year &&
              l.start.month == today.month &&
              l.start.day == today.day,
        )
        .map(card)
        .toList(growable: false);
    final weekEnd = now.add(const Duration(days: 7));
    final dueThisWeek =
        s.assignments
            .where((a) => a.dueAt.isAfter(now) && !a.dueAt.isAfter(weekEnd))
            .toList()
          ..sort((a, b) => a.dueAt.compareTo(b.dueAt));
    final allDue =
        s.assignments
            .where((a) => a.dueAt.isAfter(now) && !item(a).submitted)
            .toList()
          ..sort((a, b) => a.dueAt.compareTo(b.dueAt));
    final unread =
        (unreadNotifications?.call() ??
              s.notifications.where((n) => !n.read).toList())
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return MyDay(
      date: today,
      nextLecture: upcoming.isEmpty ? null : card(upcoming.first),
      todayLectures: todayLectures,
      upcomingAssignments: dueThisWeek.map(item).toList(growable: false),
      nextAssignment: allDue.isEmpty ? null : item(allDue.first),
      newNotifications: unread,
      notificationsEnabled: notificationsEnabled,
    );
  }
}
