import 'package:ahead/data/fake/fake_store.dart';
import 'package:ahead/data/fake/noa_scenario.dart';
import 'package:ahead/data/fake/per_account.dart';
import 'package:ahead/domain/core/domain_error.dart';
import 'package:ahead/domain/core/result.dart';
import 'package:ahead/domain/core/snapshot.dart';
import 'package:ahead/domain/models/lecture.dart';
import 'package:ahead/domain/models/lecture_mode.dart';
import 'package:ahead/domain/models/practice.dart';
import 'package:ahead/domain/repositories/lecture_mode_repository.dart';

/// Fake [LectureModeRepository] (S-8, FR-8, FR-9). **Mock only:** marks live
/// in this app session's memory, per demo account; nothing is sent anywhere.
///
/// With [demoAlwaysLive] (the demo app), Data Structures lecture 6 counts as
/// happening now at any hour, so lecture mode can be shown whenever the demo
/// runs. Without it (tests), only a lecture whose time window contains the
/// clock is live.
class FakeLectureModeRepository implements LectureModeRepository {
  FakeLectureModeRepository({
    DateTime Function()? clock,
    Duration latency = Duration.zero,
    FakeStore? store,
    String? Function()? accountId,
    this.demoAlwaysLive = false,
  }) : _ownsStore = store == null,
       _store = store ?? FakeStore(clock: clock, latency: latency),
       _accountId = accountId {
    _marks = PerAccount(_seed, accountId: accountId);
  }

  final FakeStore _store;
  final bool _ownsStore;
  final String? Function()? _accountId;

  /// See the class comment.
  final bool demoAlwaysLive;

  /// The account's marks, oldest first.
  late final PerAccount<List<TrackedMark>> _marks;
  var _nextId = 0;

  String get _owner => _accountId?.call() ?? NoaScenario.userId;

  List<TrackedMark> _seed() => [
    for (final m in NoaScenario(_store.clock()).pastMarks(_owner))
      TrackedMark(
        mark: m,
        sync: MarkSync.synced,
        undoUntil: m.markedAt.add(markUndoWindow),
      ),
  ];

  /// Lectures last 90 minutes when the calendar gives no end time.
  static const Duration _defaultLength = Duration(minutes: 90);

  /// The lecture happening now, or null.
  LiveLecture? get liveLecture {
    final scenario = NoaScenario(_store.clock());
    final now = _store.clock();
    Lecture? live;
    for (final l in scenario.lectures) {
      final end = l.end ?? l.start.add(_defaultLength);
      if (!now.isBefore(l.start) && now.isBefore(end)) live = l;
    }
    if (live == null && demoAlwaysLive) live = scenario.dsLecture6;
    if (live == null) return null;
    return LiveLecture(
      lecture: live,
      courseName: NoaScenario.courseName(live.courseId),
      slideCount: NoaScenario.slideCounts[live.id] ?? 1,
    );
  }

  /// The signed-in account's marks on [lectureId], oldest first. Used by the
  /// fake practice and notifications repositories.
  List<ConfusionMark> marksOf(String lectureId) => [
    for (final t in _marks.current)
      if (t.mark.lectureId == lectureId) t.mark,
  ];

  /// Every mark of the signed-in account, oldest first.
  List<ConfusionMark> get allMarks => [for (final t in _marks.current) t.mark];

  @override
  Stream<Snapshot<LiveLecture>> watchLiveLecture() => _store.watch(() {
    final live = liveLecture;
    final sync = SyncInfo(lastUpdated: _store.clock());
    return live == null ? Empty(sync: sync) : Ready(live, sync: sync);
  });

  @override
  Future<Result<MarkReceipt>> markConfusion({
    required String lectureId,
    required int slide,
  }) async {
    final live = liveLecture;
    if (live == null || live.lecture.id != lectureId) {
      return const Err(DomainError(DomainErrorKind.notFound));
    }
    if (slide < 1 || slide > live.slideCount) {
      return const Err(DomainError(DomainErrorKind.invalidInput));
    }
    final now = _store.clock();
    final tracked = TrackedMark(
      mark: ConfusionMark(
        id: 'mark-${_nextId++}',
        userId: _owner,
        lectureId: lectureId,
        slide: slide,
        markedAt: now,
      ),
      sync: MarkSync.synced,
      undoUntil: now.add(markUndoWindow),
    );
    _marks.current.add(tracked);
    _store.notify();
    return Ok(MarkReceipt(mark: tracked, duplicate: false));
  }

  @override
  Future<Result<void>> undoMark(String markId) async {
    final marks = _marks.current;
    final index = marks.indexWhere((t) => t.mark.id == markId);
    if (index < 0) return const Err(DomainError(DomainErrorKind.notFound));
    marks.removeAt(index);
    _store.notify();
    return const Ok(null);
  }

  @override
  Stream<Snapshot<List<TrackedMark>>> watchMarks(String lectureId) =>
      _store.watch(() {
        final list = [
          for (final t in _marks.current.reversed)
            if (t.mark.lectureId == lectureId) t,
        ];
        final sync = SyncInfo(lastUpdated: _store.clock());
        return list.isEmpty ? Empty(sync: sync) : Ready(list, sync: sync);
      });

  /// Clears the account's marks (used by the fake "delete all data").
  void clearAll() {
    _marks.clearCurrent();
    _store.notify();
  }

  Future<void> dispose() async {
    if (_ownsStore) await _store.dispose();
  }
}
