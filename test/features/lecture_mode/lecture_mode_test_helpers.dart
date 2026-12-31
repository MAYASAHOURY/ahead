import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_theme.dart';
import 'package:ahead/data/fake/fake.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/lecture_mode/lecture_mode_screen.dart';
import 'package:ahead/features/lecture_mode/slide_memory.dart';

import '../../helpers/pump_he.dart';

final AppLocalizations he = lookupAppLocalizations(const Locale('he'));
final AppLocalizations en = lookupAppLocalizations(const Locale('en'));

/// Monday 14.12.2026, 10:30: Noa is in "מבני נתונים" lecture 6 (10:00-11:30).
final DateTime kNow = DateTime(2026, 12, 14, 10, 30);
final NoaScenario noa = NoaScenario(kNow);
final SyncInfo sync = SyncInfo(lastUpdated: kNow);

final LiveLecture ds6 = LiveLecture(
  lecture: noa.dsLecture6,
  courseName: 'מבני נתונים',
  slideCount: 30,
);
final LiveLecture os4 = LiveLecture(
  lecture: noa.osLecture4,
  courseName: 'מערכות הפעלה',
  slideCount: 26,
);

/// The stable keys agreed with Maya for S-8 (sprint guidelines §5).
const markKey = ValueKey('lecture-mode.mark-button');
const pickerKey = ValueKey('lecture-mode.slide-picker');
const prevKey = ValueKey('lecture-mode.slide-prev');
const nextKey = ValueKey('lecture-mode.slide-next');
const undoKey = ValueKey('lecture-mode.undo');
const practiceKey = ValueKey('lecture-mode.open-practice');

/// A mark on [slide] of lecture 6 made at [at].
TrackedMark tracked(
  int slide,
  DateTime at, {
  MarkSync state = MarkSync.synced,
  String lectureId = 'lecture-ds-6',
}) => TrackedMark(
  mark: ConfusionMark(
    id: 'mark-$lectureId-$slide',
    userId: 'u-noa',
    lectureId: lectureId,
    slide: slide,
    markedAt: at,
  ),
  sync: state,
  undoUntil: at.add(markUndoWindow),
);

/// Test-only [LectureModeRepository] (lib/data/fake is Maya's). Marks follow
/// contract v0.3: a new mark is `pending`, the same slide again within
/// [markUndoWindow] answers `duplicate: true`, and undo after the window is
/// `undoExpired`. A test can also push live-lecture snapshots, hold a mark in
/// flight ([gate]) or make a call fail.
class StubLectureMode implements LectureModeRepository {
  StubLectureMode({
    required this.clock,
    this.lives = const [],
    List<TrackedMark> marks = const [],
    this.marksSnapshots = const [],
    this.markError,
    this.undoError,
  }) : _marks = [...marks];

  final DateTime Function() clock;

  /// One live-lecture snapshot per `watchLiveLecture` call (the last one
  /// repeats). Empty list: the stream never emits (loading).
  final List<Snapshot<LiveLecture>> lives;

  /// Fixed marks snapshots, one per `watchMarks` call; once they run out the
  /// stream shows the stub's real marks.
  final List<Snapshot<List<TrackedMark>>> marksSnapshots;

  DomainError? markError;
  DomainError? undoError;
  Completer<void>? gate;

  final List<TrackedMark> _marks;
  final _livePushes = StreamController<Snapshot<LiveLecture>>.broadcast();
  final _changes = StreamController<void>.broadcast();
  var _nextId = 0;

  var liveWatches = 0;
  var marksWatches = 0;
  final markCalls = <int>[];
  final undoCalls = <String>[];

  /// The lecture ids S-9 was opened for.
  final practiceOpened = <String>[];

  /// Marks of the lecture that exist now, oldest first.
  List<TrackedMark> get marks => List.unmodifiable(_marks);

  /// Sends [snapshot] to every live-lecture watcher (e.g. the lecture ends).
  void pushLive(Snapshot<LiveLecture> snapshot) => _livePushes.add(snapshot);

  /// Every pending mark reaches the backend.
  void syncAll() {
    for (var i = 0; i < _marks.length; i++) {
      final t = _marks[i];
      _marks[i] = TrackedMark(
        mark: t.mark,
        sync: MarkSync.synced,
        undoUntil: t.undoUntil,
      );
    }
    _changes.add(null);
  }

  void dispose() {
    unawaited(_livePushes.close());
    unawaited(_changes.close());
  }

  @override
  Stream<Snapshot<LiveLecture>> watchLiveLecture() {
    final index = liveWatches < lives.length ? liveWatches : lives.length - 1;
    liveWatches++;
    StreamSubscription<Snapshot<LiveLecture>>? pushes;
    late final StreamController<Snapshot<LiveLecture>> out;
    out = StreamController<Snapshot<LiveLecture>>(
      onListen: () {
        if (index >= 0) out.add(lives[index]);
        pushes = _livePushes.stream.listen(out.add);
      },
      onCancel: () async {
        await pushes?.cancel();
        await out.close();
      },
    );
    return out.stream;
  }

  @override
  Stream<Snapshot<List<TrackedMark>>> watchMarks(String lectureId) {
    final index = marksWatches++;
    if (index < marksSnapshots.length) {
      return Stream.value(marksSnapshots[index]);
    }
    Snapshot<List<TrackedMark>> read() {
      final list = [
        for (final t in _marks.reversed)
          if (t.mark.lectureId == lectureId) t,
      ];
      return list.isEmpty ? Empty(sync: sync) : Ready(list, sync: sync);
    }

    StreamSubscription<void>? changes;
    late final StreamController<Snapshot<List<TrackedMark>>> out;
    out = StreamController<Snapshot<List<TrackedMark>>>(
      onListen: () {
        out.add(read());
        changes = _changes.stream.listen((_) => out.add(read()));
      },
      onCancel: () async {
        await changes?.cancel();
        await out.close();
      },
    );
    return out.stream;
  }

  @override
  Future<Result<MarkReceipt>> markConfusion({
    required String lectureId,
    required int slide,
  }) async {
    markCalls.add(slide);
    await gate?.future;
    final error = markError;
    if (error != null) return Err(error);
    final now = clock();
    for (final t in _marks.reversed) {
      if (t.mark.lectureId == lectureId &&
          t.mark.slide == slide &&
          t.canUndoAt(now)) {
        return Ok(MarkReceipt(mark: t, duplicate: true));
      }
    }
    final mark = TrackedMark(
      mark: ConfusionMark(
        id: 'new-${_nextId++}',
        userId: 'u-noa',
        lectureId: lectureId,
        slide: slide,
        markedAt: now,
      ),
      sync: MarkSync.pending,
      undoUntil: now.add(markUndoWindow),
    );
    _marks.add(mark);
    _changes.add(null);
    return Ok(MarkReceipt(mark: mark, duplicate: false));
  }

  @override
  Future<Result<void>> undoMark(String markId) async {
    undoCalls.add(markId);
    final error = undoError;
    if (error != null) return Err(error);
    final index = _marks.indexWhere((t) => t.mark.id == markId);
    if (index < 0) return const Err(DomainError(DomainErrorKind.notFound));
    if (!_marks[index].canUndoAt(clock())) {
      return const Err(DomainError(DomainErrorKind.undoExpired));
    }
    _marks.removeAt(index);
    _changes.add(null);
    return const Ok(null);
  }
}

/// Pumps S-8 on a [StubLectureMode] in Hebrew (RTL) on a phone-sized view.
/// The screen and the stub share the test's fake clock, so the 10-second
/// undo window runs on `tester.pump` time.
Future<StubLectureMode> pumpLectureMode(
  WidgetTester tester, {
  List<Snapshot<LiveLecture>>? lives,
  List<TrackedMark> marks = const [],
  List<Snapshot<List<TrackedMark>>> marksSnapshots = const [],
  SlideMemory? memory,
  DomainError? markError,
  DomainError? undoError,
  Size size = kPhoneSize,
  Locale locale = const Locale('he'),
}) async {
  usePhoneView(tester, size: size);
  final stub = StubLectureMode(
    clock: tester.binding.clock.now,
    lives: lives ?? [Ready(ds6, sync: sync)],
    marks: marks,
    marksSnapshots: marksSnapshots,
    markError: markError,
    undoError: undoError,
  );
  addTearDown(stub.dispose);
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AheadTheme.light(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: LectureModeScreen(
        repository: stub,
        onOpenPractice: stub.practiceOpened.add,
        slideMemory: memory ?? SlideMemory(),
        clock: tester.binding.clock.now,
      ),
    ),
  );
  await tester.pump();
  await tester.pump();
  return stub;
}

/// Text inside the snackbar.
Finder inSnackBar(String text) =>
    find.descendant(of: find.byType(SnackBar), matching: find.text(text));

/// Text on the big button.
Finder onButton(String text) =>
    find.descendant(of: find.byKey(markKey), matching: find.text(text));

/// Taps the big button and lets the mark come back (no time passes).
Future<void> tapMark(WidgetTester tester) async {
  await tester.tap(find.byKey(markKey));
  await tester.pump();
}
