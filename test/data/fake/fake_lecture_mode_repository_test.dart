import 'dart:async';

import 'package:ahead/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fakes.dart';
import 'fake_test_utils.dart';

/// Lecture mode (S-8, FR-8, FR-9): contract v0.3 and the business rules
/// (double tap, undo window, offline queue).
void main() {
  // Monday 15 Dec 2026, 10:20: Data Structures lecture 6 (10:00–11:30) is on.
  DateTime duringLecture() => DateTime(2026, 12, 15, 10, 20);

  group('FakeLectureModeRepository: contract v0.3', () {
    late FakeStore store;
    late FakeLectureModeRepository repo;
    String? account = 'account-a';

    setUp(() {
      account = 'account-a';
      store = FakeStore(clock: duringLecture);
      repo = FakeLectureModeRepository(store: store, accountId: () => account);
    });

    tearDown(() => store.dispose());

    test('the lecture whose time window contains now is live (FR-8)', () async {
      final snapshot = await settled(repo.watchLiveLecture());
      final live = (snapshot as Ready<LiveLecture>).data;
      expect(live.lecture.id, 'lecture-ds-6');
      expect(live.courseName, 'מבני נתונים');
      expect(live.slideCount, 30);
    });

    test('no lecture now → Empty', () async {
      final early = FakeStore(clock: morning);
      addTearDown(early.dispose);
      final r = FakeLectureModeRepository(store: early);
      expect(await settled(r.watchLiveLecture()), isA<Empty<LiveLecture>>());
    });

    test('demo mode: lecture 6 is live at any hour', () async {
      final night = FakeStore(clock: () => DateTime(2026, 12, 15, 23));
      addTearDown(night.dispose);
      final r = FakeLectureModeRepository(store: night, demoAlwaysLive: true);
      final snapshot = await settled(r.watchLiveLecture());
      expect((snapshot as Ready<LiveLecture>).data.lecture.id, 'lecture-ds-6');
    });

    test('a mark is saved with slide, time and owner (FR-9)', () async {
      final result = await repo.markConfusion(
        lectureId: 'lecture-ds-6',
        slide: 12,
      );
      final receipt = (result as Ok<MarkReceipt>).value;
      expect(receipt.duplicate, isFalse);
      expect(receipt.mark.mark.slide, 12);
      expect(receipt.mark.mark.userId, 'account-a');
      expect(receipt.mark.mark.markedAt, duringLecture());
      expect(
        receipt.mark.undoUntil,
        duringLecture().add(const Duration(seconds: 10)),
      );

      final marks = await settled(repo.watchMarks('lecture-ds-6'));
      final listed = (marks as Ready<List<TrackedMark>>).data.single;
      expect(listed.mark, receipt.mark.mark);
      expect(listed.undoUntil, receipt.mark.undoUntil);
    });

    test('slide outside the deck → invalidInput', () async {
      for (final slide in [0, 31, -1]) {
        expect(
          await repo.markConfusion(lectureId: 'lecture-ds-6', slide: slide),
          const Err<MarkReceipt>(DomainError(DomainErrorKind.invalidInput)),
          reason: 'slide $slide',
        );
      }
    });

    test('marking a lecture that is not live → notFound', () async {
      expect(
        await repo.markConfusion(lectureId: 'lecture-ds-7', slide: 1),
        const Err<MarkReceipt>(DomainError(DomainErrorKind.notFound)),
      );
    });

    test('marks are listed newest first', () async {
      await repo.markConfusion(lectureId: 'lecture-ds-6', slide: 3);
      await repo.markConfusion(lectureId: 'lecture-ds-6', slide: 8);
      final marks = await settled(repo.watchMarks('lecture-ds-6'));
      final slides = (marks as Ready<List<TrackedMark>>).data.map(
        (t) => t.mark.slide,
      );
      expect(slides, [8, 3]);
    });

    test('undo removes the mark; unknown id → notFound', () async {
      final receipt =
          (await repo.markConfusion(lectureId: 'lecture-ds-6', slide: 5)
                  as Ok<MarkReceipt>)
              .value;
      expect(await repo.undoMark(receipt.mark.mark.id), const Ok<void>(null));
      expect(
        await settled(repo.watchMarks('lecture-ds-6')),
        isA<Empty<List<TrackedMark>>>(),
      );
      expect(
        await repo.undoMark('mark-missing'),
        const Err<void>(DomainError(DomainErrorKind.notFound)),
      );
    });

    test('last week\'s demo marks are there for every account', () async {
      final marks = await settled(repo.watchMarks('lecture-ds-5'));
      final list = (marks as Ready<List<TrackedMark>>).data;
      expect(list.map((t) => t.mark.slide), [15, 9, 4]);
      expect(list.every((t) => t.mark.userId == 'account-a'), isTrue);
    });

    test('another account never sees these marks (NFR-5)', () async {
      final receipt =
          (await repo.markConfusion(lectureId: 'lecture-ds-6', slide: 7)
                  as Ok<MarkReceipt>)
              .value;
      account = 'account-b';
      expect(
        await settled(repo.watchMarks('lecture-ds-6')),
        isA<Empty<List<TrackedMark>>>(),
      );
      expect(
        await repo.undoMark(receipt.mark.mark.id),
        const Err<void>(DomainError(DomainErrorKind.notFound)),
      );
    });

    test('clearAll removes the account\'s new marks', () async {
      await repo.markConfusion(lectureId: 'lecture-ds-6', slide: 2);
      repo.clearAll();
      expect(repo.marksOf('lecture-ds-6'), isEmpty);
    });
  });

  group('FakeLectureModeRepository: rules (US-4, NFR-2, NFR-9)', () {
    late DateTime now;
    late FakeStore store;
    late FakeLectureModeRepository repo;

    setUp(() {
      now = duringLecture();
      store = FakeStore(clock: () => now);
      repo = FakeLectureModeRepository(store: store);
    });

    tearDown(() => repo.dispose());

    Future<MarkReceipt> mark(int slide) async =>
        (await repo.markConfusion(lectureId: 'lecture-ds-6', slide: slide)
                as Ok<MarkReceipt>)
            .value;

    test('double tap on the same slide within 10 s gives one mark', () async {
      final first = await mark(12);
      now = now.add(const Duration(seconds: 9));
      final second = await mark(12);
      expect(second.duplicate, isTrue);
      expect(second.mark.mark.id, first.mark.mark.id);
      expect(repo.marksOf('lecture-ds-6'), hasLength(1));
    });

    test('same slide after 10 s, or another slide, is a new mark', () async {
      await mark(12);
      expect((await mark(13)).duplicate, isFalse);
      now = now.add(const Duration(seconds: 10));
      expect((await mark(12)).duplicate, isFalse);
      expect(repo.marksOf('lecture-ds-6'), hasLength(3));
    });

    test('undo works at 9.9 s and fails at 10 s (FR-9)', () async {
      final a = await mark(4);
      final b = await mark(5);
      now = now.add(const Duration(milliseconds: 9900));
      expect(await repo.undoMark(a.mark.mark.id), const Ok<void>(null));

      now = duringLecture().add(const Duration(seconds: 10));
      expect(
        await repo.undoMark(b.mark.mark.id),
        const Err<void>(DomainError(DomainErrorKind.undoExpired)),
      );
      expect(repo.marksOf('lecture-ds-6').single.slide, 5);
    });

    test('a mark is pending at once, then synced', () async {
      final receipt = await mark(7);
      expect(receipt.mark.sync, MarkSync.pending);
      await flush();
      final s = await settled(repo.watchMarks('lecture-ds-6'));
      expect((s as Ready<List<TrackedMark>>).data.single.sync, MarkSync.synced);
      expect(repo.sentInOrder, [receipt.mark.mark.id]);
    });

    test('offline: marks stay pending and are sent in order later', () async {
      repo.offline = true;
      final ids = [
        for (final slide in [3, 8, 21]) (await mark(slide)).mark.mark.id,
      ];
      await flush();
      expect(repo.sentInOrder, isEmpty);
      final pending = await settled(repo.watchMarks('lecture-ds-6'));
      expect(
        (pending as Ready<List<TrackedMark>>).data.map((t) => t.sync).toSet(),
        {MarkSync.pending},
      );

      repo.offline = false;
      expect(repo.sentInOrder, ids);
      final synced = await settled(repo.watchMarks('lecture-ds-6'));
      expect(
        (synced as Ready<List<TrackedMark>>).data.map((t) => t.sync).toSet(),
        {MarkSync.synced},
      );
    });

    test('a pending mark that is undone is never sent', () async {
      repo.offline = true;
      final kept = await mark(2);
      final undone = await mark(9);
      expect(await repo.undoMark(undone.mark.mark.id), const Ok<void>(null));
      repo.offline = false;
      expect(repo.sentInOrder, [kept.mark.mark.id]);
    });

    test(
      'marking answers within 0.5 s even on a slow network (NFR-2)',
      () async {
        final slow = FakeStore(
          clock: duringLecture,
          latency: const Duration(seconds: 2),
        );
        final r = FakeLectureModeRepository(store: slow);
        addTearDown(r.dispose);
        final watch = Stopwatch()..start();
        final result = await r.markConfusion(
          lectureId: 'lecture-ds-6',
          slide: 1,
        );
        watch.stop();
        expect(result.isOk, isTrue);
        expect(watch.elapsed, lessThan(const Duration(milliseconds: 500)));
      },
    );
  });

  test('delete all data clears lecture marks (US-7)', () async {
    final store = FakeStore(clock: duringLecture);
    final auth = FakeAuthRepository();
    addTearDown(() async {
      await auth.dispose();
      await store.dispose();
    });
    final lectureMode = FakeLectureModeRepository(
      store: store,
      accountId: () => auth.currentUser?.id,
    );
    final settings = FakeSettingsRepository(
      auth: auth,
      lectureMode: lectureMode,
      store: store,
    );
    await auth.signUpWithEmail(
      name: 'נועה',
      email: 'noa@example.com',
      password: 'test-only-pass',
    );
    await lectureMode.markConfusion(lectureId: 'lecture-ds-6', slide: 12);
    expect(lectureMode.marksOf('lecture-ds-6'), hasLength(1));

    expect(await settings.deleteAllData(), const Ok<void>(null));
    expect(lectureMode.marksOf('lecture-ds-6'), isEmpty);
  });

  test('model: canUndoAt is true only before undoUntil', () {
    final at = DateTime(2026, 12, 15, 10, 20);
    final tracked = TrackedMark(
      mark: ConfusionMark(
        id: 'm',
        userId: 'u',
        lectureId: 'l',
        slide: 1,
        markedAt: at,
      ),
      sync: MarkSync.pending,
      undoUntil: at.add(markUndoWindow),
    );
    expect(tracked.canUndoAt(at.add(const Duration(seconds: 9))), isTrue);
    expect(tracked.canUndoAt(at.add(const Duration(seconds: 10))), isFalse);
  });

  group('FakeLectureModeRepository: the lecture ends while watching', () {
    // These run on the widget-test clock, so the 70-minute wait costs no real
    // time. Nothing is awaited after the cancel: a stream cancel completes
    // outside the fake clock and the test would never continue.
    testWidgets('Empty is emitted by itself when the live lecture ends', (
      tester,
    ) async {
      var now = duringLecture();
      final store = FakeStore(clock: () => now);
      final repo = FakeLectureModeRepository(store: store);
      final seen = <Snapshot<LiveLecture>>[];
      final sub = repo.watchLiveLecture().listen(seen.add);
      await tester.pump(const Duration(milliseconds: 1));
      expect(seen.last, isA<Ready<LiveLecture>>());

      // Data Structures lecture 6 ends at 11:30.
      now = DateTime(2026, 12, 15, 11, 30);
      await tester.pump(const Duration(minutes: 70));
      expect(seen.last, isA<Empty<LiveLecture>>());
      expect(
        await repo.markConfusion(lectureId: 'lecture-ds-6', slide: 3),
        const Err<MarkReceipt>(DomainError(DomainErrorKind.notFound)),
      );

      unawaited(sub.cancel());
    });

    testWidgets('the demo falls back to its stand-in lecture at the end', (
      tester,
    ) async {
      // Operating Systems lecture 4 runs 14:00-15:30 on the same day.
      var now = DateTime(2026, 12, 15, 15, 20);
      final store = FakeStore(clock: () => now);
      final repo = FakeLectureModeRepository(
        store: store,
        demoAlwaysLive: true,
      );
      final seen = <String>[];
      final sub = repo.watchLiveLecture().listen((s) {
        if (s is Ready<LiveLecture>) seen.add(s.data.lecture.id);
      });
      await tester.pump(const Duration(milliseconds: 1));
      expect(seen, ['lecture-os-4']);

      now = DateTime(2026, 12, 15, 15, 30);
      await tester.pump(const Duration(minutes: 10));
      expect(seen, ['lecture-os-4', 'lecture-ds-6']);

      unawaited(sub.cancel());
    });

    testWidgets('cancelling the subscription leaves no timer behind', (
      tester,
    ) async {
      final store = FakeStore(clock: duringLecture);
      final repo = FakeLectureModeRepository(store: store);
      final sub = repo.watchLiveLecture().listen((_) {});
      await tester.pump(const Duration(milliseconds: 1));
      // Cancelling stops the timer at once. The test binding fails this test
      // if a timer is still pending when it ends.
      unawaited(sub.cancel());
    });
  });
}
