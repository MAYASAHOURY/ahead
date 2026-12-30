import 'package:ahead/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fakes.dart';
import 'fake_test_utils.dart';

/// Explanations and practice (S-9, FR-10, FR-11, FR-18): contract v0.3 and
/// the business rules (preparing → ready, retry, final answer, undo).
void main() {
  DateTime duringLecture() => DateTime(2026, 12, 15, 10, 20);

  group('FakePracticeRepository: contract v0.3', () {
    late FakeStore store;
    late FakeLectureModeRepository lectureMode;
    late FakePracticeRepository practice;
    String? account = 'account-a';

    setUp(() {
      account = 'account-a';
      store = FakeStore(clock: duringLecture);
      lectureMode = FakeLectureModeRepository(
        store: store,
        accountId: () => account,
      );
      practice = FakePracticeRepository(
        lectureMode: lectureMode,
        store: store,
        accountId: () => account,
      );
    });

    tearDown(() => store.dispose());

    Future<List<ExplanationItem>> itemsOf(String lectureId) async {
      final s = await settled(practice.watchExplanations(lectureId));
      return (s as Ready<List<ExplanationItem>>).data;
    }

    test('last week\'s marks show ready, failed and preparing', () async {
      final items = await itemsOf('lecture-ds-5');
      expect(items.map((i) => i.mark.slide), [4, 9, 15]);
      expect(items.map((i) => i.status), [
        ExplanationStatus.ready,
        ExplanationStatus.failed,
        ExplanationStatus.preparing,
      ]);
      expect(items[0].explanation!.body, contains('שקופית 4'));
      expect(items[1].explanation, isNull);
      expect(items[2].explanation, isNull);
    });

    test('explanations stay within 250 words (FR-10)', () async {
      for (final item in await itemsOf('lecture-ds-5')) {
        final body = item.explanation?.body;
        if (body == null) continue;
        expect(body.split(RegExp(r'\s+')).length, lessThanOrEqualTo(250));
      }
    });

    test('a new mark gets an explanation with 3 valid questions', () async {
      final receipt =
          (await lectureMode.markConfusion(lectureId: 'lecture-ds-6', slide: 12)
                  as Ok<MarkReceipt>)
              .value;
      final item = (await itemsOf('lecture-ds-6')).single;
      expect(item.mark, receipt.mark.mark);
      expect(item.status, ExplanationStatus.ready);

      final s = await settled(practice.watchPractice(item.explanation!.id));
      final questions = (s as Ready<List<PracticeQuestion>>).data;
      expect(questions, hasLength(3));
      expect(questions.every((q) => q.isValid), isTrue);
    });

    test('no marks → Empty (US-5)', () async {
      expect(
        await settled(practice.watchExplanations('lecture-ds-7')),
        isA<Empty<List<ExplanationItem>>>(),
      );
    });

    test('answer gives immediate feedback; bad option or id fails', () async {
      final ready = (await itemsOf('lecture-ds-5')).first;
      final s = await settled(practice.watchPractice(ready.explanation!.id));
      final q = (s as Ready<List<PracticeQuestion>>).data.first;

      final right = await practice.answer(questionId: q.id, option: q.correct);
      expect((right as Ok<AnswerFeedback>).value.isCorrect, isTrue);

      final q2 = (s).data[1];
      final wrongOption = (q2.correct + 1) % 4;
      final wrong = await practice.answer(
        questionId: q2.id,
        option: wrongOption,
      );
      final feedback = (wrong as Ok<AnswerFeedback>).value;
      expect(feedback.isCorrect, isFalse);
      expect(feedback.correct, q2.correct);

      expect(
        await practice.answer(questionId: s.data[2].id, option: 4),
        const Err<AnswerFeedback>(DomainError(DomainErrorKind.invalidInput)),
      );
      expect(
        await practice.answer(questionId: 'question-missing', option: 0),
        const Err<AnswerFeedback>(DomainError(DomainErrorKind.notFound)),
      );
    });

    test('practice for a failed or preparing explanation → notFound', () async {
      for (final markId in ['mark-ds-5-s9', 'mark-ds-5-s15']) {
        expect(
          await settled(
            practice.watchPractice(
              FakePracticeRepository.explanationIdOf(markId),
            ),
          ),
          const Failed<List<PracticeQuestion>>(
            DomainError(DomainErrorKind.notFound),
          ),
          reason: markId,
        );
      }
    });

    test('retry a failed explanation; retry a ready one fails', () async {
      expect(
        await practice.retryExplanation('mark-ds-5-s9'),
        const Ok<void>(null),
      );
      expect(
        (await itemsOf('lecture-ds-5'))[1].status,
        ExplanationStatus.ready,
      );
      expect(
        await practice.retryExplanation('mark-ds-5-s4'),
        const Err<void>(DomainError(DomainErrorKind.invalidInput)),
      );
      expect(
        await practice.retryExplanation('mark-missing'),
        const Err<void>(DomainError(DomainErrorKind.notFound)),
      );
    });

    test('rating is saved and can change (FR-18)', () async {
      final id = FakePracticeRepository.explanationIdOf('mark-ds-5-s4');
      expect(
        await practice.rateExplanation(id, Rating.up),
        const Ok<void>(null),
      );
      expect(
        await practice.rateExplanation(id, Rating.down),
        const Ok<void>(null),
      );
      expect(
        (await itemsOf('lecture-ds-5')).first.explanation!.myRating,
        Rating.down,
      );
      expect(
        await practice.rateExplanation(
          FakePracticeRepository.explanationIdOf('mark-ds-5-s9'),
          Rating.up,
        ),
        const Err<void>(DomainError(DomainErrorKind.notFound)),
      );
    });

    test(
      'another account sees none of this account\'s practice (NFR-5)',
      () async {
        await lectureMode.markConfusion(lectureId: 'lecture-ds-6', slide: 3);
        final id = (await itemsOf('lecture-ds-6')).single.explanation!.id;
        await practice.rateExplanation(
          FakePracticeRepository.explanationIdOf('mark-ds-5-s4'),
          Rating.up,
        );

        account = 'account-b';
        expect(
          await settled(practice.watchExplanations('lecture-ds-6')),
          isA<Empty<List<ExplanationItem>>>(),
        );
        expect(
          await settled(practice.watchPractice(id)),
          const Failed<List<PracticeQuestion>>(
            DomainError(DomainErrorKind.notFound),
          ),
        );
        expect(
          (await itemsOf('lecture-ds-5')).first.explanation!.myRating,
          isNull,
        );
      },
    );

    test('clearAll resets the account\'s ratings and retries', () async {
      await practice.retryExplanation('mark-ds-5-s9');
      practice.clearAll();
      expect(
        (await itemsOf('lecture-ds-5'))[1].status,
        ExplanationStatus.failed,
      );
    });
  });

  group('FakePracticeRepository: rules (FR-10, FR-11, US-5)', () {
    late DateTime now;
    late FakeStore store;
    late FakeLectureModeRepository lectureMode;
    late FakePracticeRepository practice;

    setUp(() {
      now = duringLecture();
      store = FakeStore(clock: () => now);
      lectureMode = FakeLectureModeRepository(store: store);
      practice = FakePracticeRepository(
        lectureMode: lectureMode,
        store: store,
        preparationTime: const Duration(minutes: 10),
      );
    });

    tearDown(() async {
      await practice.dispose();
      await lectureMode.dispose();
      await store.dispose();
    });

    Future<ExplanationItem> itemOf(String markId) async {
      final s = await settled(practice.watchExplanations('lecture-ds-6'));
      return (s as Ready<List<ExplanationItem>>).data.firstWhere(
        (i) => i.mark.id == markId,
      );
    }

    Future<String> mark(int slide) async =>
        ((await lectureMode.markConfusion(
                      lectureId: 'lecture-ds-6',
                      slide: slide,
                    )
                    as Ok<MarkReceipt>)
                .value)
            .mark
            .mark
            .id;

    test('a new explanation is preparing, then ready (US-5)', () async {
      final id = await mark(12);
      expect((await itemOf(id)).status, ExplanationStatus.preparing);
      expect((await itemOf(id)).explanation, isNull);
      expect(practice.readyItems.where((i) => i.mark.id == id), isEmpty);

      now = now.add(const Duration(minutes: 9, seconds: 59));
      expect((await itemOf(id)).status, ExplanationStatus.preparing);

      now = duringLecture().add(const Duration(minutes: 10));
      final ready = await itemOf(id);
      expect(ready.status, ExplanationStatus.ready);
      expect(ready.explanation!.body, contains('שקופית 12'));
      expect(practice.readyItems.map((i) => i.mark.id), contains(id));
    });

    test('practice is not available while preparing', () async {
      final id = await mark(3);
      expect(
        await settled(
          practice.watchPractice(FakePracticeRepository.explanationIdOf(id)),
        ),
        const Failed<List<PracticeQuestion>>(
          DomainError(DomainErrorKind.notFound),
        ),
      );
    });

    test('retry prepares a failed explanation again', () async {
      expect(
        await practice.retryExplanation('mark-ds-5-s9'),
        const Ok<void>(null),
      );
      Future<ExplanationStatus> status() async {
        final s = await settled(practice.watchExplanations('lecture-ds-5'));
        return (s as Ready<List<ExplanationItem>>).data
            .firstWhere((i) => i.mark.id == 'mark-ds-5-s9')
            .status;
      }

      expect(await status(), ExplanationStatus.preparing);
      now = now.add(const Duration(minutes: 10));
      expect(await status(), ExplanationStatus.ready);
    });

    test('the first answer is final; asking again returns it', () async {
      final id = await mark(6);
      now = now.add(const Duration(minutes: 10));
      final s = await settled(
        practice.watchPractice(FakePracticeRepository.explanationIdOf(id)),
      );
      final q = (s as Ready<List<PracticeQuestion>>).data.first;
      final wrong = (q.correct + 1) % 4;

      final first = await practice.answer(questionId: q.id, option: wrong);
      final again = await practice.answer(questionId: q.id, option: q.correct);
      final invalidAgain = await practice.answer(questionId: q.id, option: 9);
      expect(first, Ok(AnswerFeedback(chosen: wrong, correct: q.correct)));
      expect(again, first);
      expect(invalidAgain, first);
    });

    test('undoing a mark removes its explanation and questions', () async {
      final id = await mark(18);
      now = now.add(const Duration(seconds: 5));
      expect(await lectureMode.undoMark(id), const Ok<void>(null));
      expect(
        await settled(practice.watchExplanations('lecture-ds-6')),
        isA<Empty<List<ExplanationItem>>>(),
      );
      expect(
        await practice.answer(
          questionId: FakePracticeRepository.questionIdOf(id, 1),
          option: 0,
        ),
        const Err<AnswerFeedback>(DomainError(DomainErrorKind.notFound)),
      );
    });

    test('the demo default prepares for five times the latency', () {
      final slow = FakeStore(
        clock: duringLecture,
        latency: const Duration(milliseconds: 400),
      );
      addTearDown(slow.dispose);
      final p = FakePracticeRepository(lectureMode: lectureMode, store: slow);
      addTearDown(p.dispose);
      expect(p.preparationTime, const Duration(seconds: 2));
    });
  });
}
