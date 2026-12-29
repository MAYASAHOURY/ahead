import 'dart:async';

import 'package:flutter/foundation.dart';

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
///
/// Rules (US-4, NFR-2, NFR-9):
/// * A mark is saved at once, without waiting for the network, as
///   [MarkSync.pending]; the fake "sends" it after the store's latency.
/// * While [offline], marks stay pending; going online sends them all, in
///   the order they were made. No mark is ever dropped.
/// * The same slide of the same lecture again within [markUndoWindow] returns
///   the existing mark (`duplicate: true`).
/// * Undo works until `undoUntil`; a pending mark that is undone is never
///   sent.
/// * [watchLiveLecture] emits again by itself when the live lecture's time
///   ends, so an open screen sees `Empty` (or the demo's stand-in lecture).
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

  static DateTime _endOf(Lecture l) => l.end ?? l.start.add(_defaultLength);

  /// The lecture whose time window contains the clock, or null.
  Lecture? _scheduledNow(NoaScenario scenario) {
    final now = _store.clock();
    Lecture? live;
    for (final l in scenario.lectures) {
      if (!now.isBefore(l.start) && now.isBefore(_endOf(l))) live = l;
    }
    return live;
  }

  /// The lecture happening now, or null.
  LiveLecture? get liveLecture {
    final scenario = NoaScenario(_store.clock());
    var live = _scheduledNow(scenario);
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
  Stream<Snapshot<LiveLecture>> watchLiveLecture() {
    // Wakes the watchers when the scheduled lecture ends. The timer lives only
    // as long as this subscription, so a disposed screen leaves nothing behind.
    Timer? atEnd;
    final source = _store.watch<LiveLecture>(() {
      atEnd?.cancel();
      atEnd = null;
      final scheduled = _scheduledNow(NoaScenario(_store.clock()));
      if (scheduled != null) {
        final wait = _endOf(scheduled).difference(_store.clock());
        atEnd = Timer(wait.isNegative ? Duration.zero : wait, () {
          if (!_disposed) _store.notify();
        });
      }
      final live = liveLecture;
      final sync = SyncInfo(lastUpdated: _store.clock());
      return live == null ? Empty(sync: sync) : Ready(live, sync: sync);
    });

    StreamSubscription<Snapshot<LiveLecture>>? inner;
    late final StreamController<Snapshot<LiveLecture>> out;
    out = StreamController<Snapshot<LiveLecture>>(
      onListen: () {
        inner = source.listen(
          out.add,
          onError: out.addError,
          onDone: out.close,
        );
      },
      onCancel: () async {
        atEnd?.cancel();
        await inner?.cancel();
      },
    );
    return out.stream;
  }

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
    final marks = _marks.current;

    // A double tap on the same slide gives one mark (US-4).
    for (final t in marks.reversed) {
      if (t.mark.lectureId == lectureId &&
          t.mark.slide == slide &&
          t.canUndoAt(now)) {
        return Ok(MarkReceipt(mark: t, duplicate: true));
      }
    }

    // Saved on the device first, sent afterwards (NFR-2, NFR-9).
    final tracked = TrackedMark(
      mark: ConfusionMark(
        id: 'mark-${_nextId++}',
        userId: _owner,
        lectureId: lectureId,
        slide: slide,
        markedAt: now,
      ),
      sync: MarkSync.pending,
      undoUntil: now.add(markUndoWindow),
    );
    marks.add(tracked);
    _store.notify();
    _scheduleSend();
    return Ok(MarkReceipt(mark: tracked, duplicate: false));
  }

  @override
  Future<Result<void>> undoMark(String markId) async {
    final marks = _marks.current;
    final index = marks.indexWhere((t) => t.mark.id == markId);
    if (index < 0) return const Err(DomainError(DomainErrorKind.notFound));
    if (!marks[index].canUndoAt(_store.clock())) {
      return const Err(DomainError(DomainErrorKind.undoExpired));
    }
    marks.removeAt(index);
    _store.notify();
    return const Ok(null);
  }

  // --- the fake "backend" queue ----------------------------------------------

  var _offline = false;
  var _disposed = false;
  final List<String> _sent = [];

  /// Simulates having no connection. Marks keep working and stay pending;
  /// setting it back to false sends every pending mark, oldest first.
  bool get offline => _offline;
  set offline(bool value) {
    _offline = value;
    if (!value) _sendPending();
  }

  /// Ids of the marks "sent" to the fake backend, in sending order.
  @visibleForTesting
  List<String> get sentInOrder => List.unmodifiable(_sent);

  void _scheduleSend() {
    if (_offline) return;
    unawaited(_store.delay().then((_) => _sendPending()));
  }

  void _sendPending() {
    if (_offline || _disposed) return;
    final marks = _marks.current;
    var changed = false;
    for (var i = 0; i < marks.length; i++) {
      if (marks[i].sync != MarkSync.pending) continue;
      _sent.add(marks[i].mark.id);
      marks[i] = TrackedMark(
        mark: marks[i].mark,
        sync: MarkSync.synced,
        undoUntil: marks[i].undoUntil,
      );
      changed = true;
    }
    if (changed) _store.notify();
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
    _disposed = true;
    if (_ownsStore) await _store.dispose();
  }
}
