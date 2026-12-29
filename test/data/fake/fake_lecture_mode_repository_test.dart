import 'package:ahead/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fakes.dart';
import 'fake_test_utils.dart';

/// Contract v0.3, lecture mode (S-8, FR-8, FR-9). The business rules (double
/// tap, undo window, offline queue) get their own tests with the logic.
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
      expect((marks as Ready<List<TrackedMark>>).data.single, receipt.mark);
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
}
