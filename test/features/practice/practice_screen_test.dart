import 'dart:async';

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/auth/widgets/demo_mode_notice.dart';
import 'package:ahead/features/practice/practice_memory.dart';
import 'package:ahead/features/practice/practice_sections.dart';

import '../../helpers/pump_he.dart';
import 'practice_test_helpers.dart';

final ConfusionMark m4 = mark(4);
final ConfusionMark m9 = mark(9, minute: 41);
final ConfusionMark m15 = mark(15, minute: 59);
final String e4 = explanationIdOf(m4);
final String e9 = explanationIdOf(m9);
String q(int n) => '$e4-q$n';

/// A tall view: every card of the list is built at once.
const Size kTall = Size(360, 3200);

Future<void> checkGuidelines(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

IconButton rateButton(WidgetTester tester, Key key) =>
    tester.widget<IconButton>(find.byKey(key));

/// The note under option [index] of [questionId] ("הבחירה שלך" …).
Finder noteOf(String questionId, int index, String note) =>
    find.descendant(of: option(questionId, index), matching: find.text(note));

void main() {
  group('ready (US-5, FR-10)', () {
    testWidgets('header, one card per mark by slide, the three states', (
      tester,
    ) async {
      await pumpPractice(
        tester,
        StubPractice(items: [preparing(m15), ready(m4), failed(m9)]),
        size: kTall,
      );

      expect(find.text(he.screenPractice), findsOneWidget);
      expect(find.text('מבני נתונים'), findsOneWidget);
      expect(
        find.text(he.practiceHeaderLine(5, 'רשימות מקושרות')),
        findsOneWidget,
      );
      expect(find.text(he.practiceMarkedCount(3)), findsOneWidget);

      // By slide: 4, 9, 15.
      final y4 = tester.getTopLeft(cardOf(m4)).dy;
      final y9 = tester.getTopLeft(cardOf(m9)).dy;
      final y15 = tester.getTopLeft(cardOf(m15)).dy;
      expect(y4, lessThan(y9));
      expect(y9, lessThan(y15));

      // Ready: the slide, when it was marked, the labels and the text.
      expect(inCard(m4, find.text(he.practiceSlideTitle(4))), findsOneWidget);
      expect(
        inCard(m4, find.text(he.practiceMarkedAt(ltrIsolate('10:18')))),
        findsOneWidget,
      );
      expect(inCard(m4, find.text(shown(bodyOf(4)))), findsOneWidget);
      expect(inCard(m4, find.byType(DemoContentLabel)), findsOneWidget);
      // On the explanation and on its questions.
      expect(inCard(m4, find.byType(AiGeneratedLabel)), findsNWidgets(2));
      expect(inCard(m4, find.text(he.practiceQuestionOf(1, 3))), findsOne);
      expect(inCard(m4, find.text(he.practiceRateQuestion)), findsOneWidget);

      // Failed: what happened, "לנסות שוב" and the lecture materials.
      expect(inCard(m9, find.text(he.practiceFailedTitle)), findsOneWidget);
      expect(inCard(m9, find.text(he.practiceFailedBody(9))), findsOneWidget);
      expect(inCard(m9, find.byKey(retryKey)), findsOneWidget);
      expect(inCard(m9, find.text(he.practiceOpenMaterials)), findsOneWidget);
      expect(inCard(m9, find.byType(AnswerOption)), findsNothing);

      // Preparing: only that it's on its way.
      expect(inCard(m15, find.text(he.practicePreparingTitle)), findsOne);
      expect(inCard(m15, find.text(he.practicePreparingBody)), findsOne);
      expect(inCard(m15, find.byType(AnswerOption)), findsNothing);
      expect(inCard(m15, find.byKey(rateUpKey)), findsNothing);

      expect(find.byType(DemoModeNotice), findsOneWidget);
      expect(find.text(he.practiceDemoBody), findsOneWidget);
    });

    testWidgets('exactly one explanation and 3 questions per mark', (
      tester,
    ) async {
      await pumpPractice(
        tester,
        StubPractice(items: [ready(m4), ready(m9)]),
        size: kTall,
      );
      for (final m in [m4, m9]) {
        expect(inCard(m, find.text(shown(bodyOf(m.slide)))), findsOneWidget);
        expect(inCard(m, find.text(he.practiceQuestionOf(1, 3))), findsOne);
        expect(inCard(m, find.byType(AnswerOption)), findsNWidgets(4));
        expect(inCard(m, find.byType(DemoContentLabel)), findsOneWidget);
      }
    });

    testWidgets('formulas keep their order inside Hebrew (bidi isolates)', (
      tester,
    ) async {
      await pumpPractice(tester, StubPractice(items: [ready(m4)]));
      expect(
        find.text(
          'שקופית 4: כדי להגיע לאיבר ה-k עוברים על k צמתים, כלומר '
          '\u2066O(k)\u2069.',
        ),
        findsOneWidget,
      );
      expect(find.text('\u2066O(log k)\u2069'), findsOneWidget);
    });
  });

  group('questions: feedback at once, the first answer is final (FR-11)', () {
    testWidgets('before a choice nothing tells which option is correct', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final practice = StubPractice(items: [ready(m4)]);
      await pumpPractice(tester, practice);

      expect(find.text(he.practiceQuestionsHeader), findsOneWidget);
      expect(
        find.text('מה הסיבוכיות של גישה לאיבר ה-k ברשימה מקושרת?'),
        findsOne,
      );
      for (var i = 0; i < 4; i++) {
        expect(option(q(1), i), findsOneWidget);
        expect(
          tester.getSemantics(option(q(1), i)),
          isSemantics(
            label: he.practiceOptionSemantics(
              'אבגד'[i],
              ['O(1)', 'O(log k)', 'O(k)', 'O(k²)'][i],
            ),
            isButton: true,
            hasTapAction: true,
          ),
        );
      }
      expect(find.text(he.practiceCorrectAnswer), findsNothing);
      expect(find.text(he.practiceYourChoice), findsNothing);
      expect(find.byType(AnswerFeedbackLine), findsNothing);
      expect(find.byKey(nextKey), findsNothing);
      expect(practice.answers, isEmpty);
      semantics.dispose();
    });

    testWidgets('a correct choice: "נכון!" at once, and the question locks', (
      tester,
    ) async {
      final practice = StubPractice(items: [ready(m4)]);
      await pumpPractice(tester, practice);

      await tapInList(tester, option(q(1), 2));
      expect(practice.answers, [(q(1), 2)]);
      expect(find.text(he.practiceFeedbackCorrect), findsOneWidget);
      expect(
        noteOf(
          q(1),
          2,
          '${he.practiceYourChoice} · ${he.practiceCorrectAnswer}',
        ),
        findsOneWidget,
      );

      // Locked: another option asks nothing and changes nothing.
      await tapInList(tester, option(q(1), 0));
      expect(practice.answers, hasLength(1));
      expect(find.text(he.practiceFeedbackCorrect), findsOneWidget);
    });

    testWidgets('a wrong choice: "לא נכון", and the correct one, in words', (
      tester,
    ) async {
      await pumpPractice(tester, StubPractice(items: [ready(m4)]));

      await tapInList(tester, option(q(1), 0));
      expect(
        find.text(he.practiceFeedbackWrong('ג', shown('O(k)'))),
        findsOneWidget,
      );
      expect(noteOf(q(1), 0, he.practiceYourChoice), findsOneWidget);
      expect(noteOf(q(1), 2, he.practiceCorrectAnswer), findsOneWidget);
      // Not by color alone: ✗ on the choice, ✓ on the correct option.
      expect(
        find.descendant(
          of: option(q(1), 0),
          matching: find.byIcon(CupertinoIcons.xmark_circle_fill),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: option(q(1), 2),
          matching: find.byIcon(AheadIcons.done),
        ),
        findsOneWidget,
      );
      expect(noteOf(q(1), 1, he.practiceYourChoice), findsNothing);
      // Every letter stays, so "היא ג" points at a letter on screen.
      for (final (i, letter) in [(0, 'א'), (1, 'ב'), (2, 'ג'), (3, 'ד')]) {
        expect(
          find.descendant(of: option(q(1), i), matching: find.text(letter)),
          findsOneWidget,
        );
      }
    });

    testWidgets('"לשאלה הבאה" through all 3, then "ענית נכון על 2 מתוך 3"', (
      tester,
    ) async {
      await pumpPractice(tester, StubPractice(items: [ready(m4)]));

      await tapInList(tester, option(q(1), 2));
      await tapInList(tester, find.byKey(nextKey));
      expect(find.text(he.practiceQuestionOf(2, 3)), findsOneWidget);
      expect(find.byType(AnswerFeedbackLine), findsNothing);

      await tapInList(tester, option(q(2), 0));
      expect(
        find.text(he.practiceFeedbackWrong('ב', 'שני מצביעים')),
        findsOneWidget,
      );
      await tapInList(tester, find.byKey(nextKey));
      expect(find.text(he.practiceQuestionOf(3, 3)), findsOneWidget);

      await tapInList(tester, option(q(3), 2));
      expect(find.byKey(nextKey), findsNothing);
      expect(find.text(he.practiceScore(2, 3)), findsOneWidget);
    });

    testWidgets('one answer per tap: a second tap while checking adds none', (
      tester,
    ) async {
      final practice = StubPractice(items: [ready(m4)])..gate = Completer();
      await pumpPractice(tester, practice);

      await tapInList(tester, option(q(1), 0));
      await tapInList(tester, option(q(1), 1));
      expect(practice.answers, [(q(1), 0)]);
      practice.gate!.complete();
      await settle(tester);
      expect(noteOf(q(1), 0, he.practiceYourChoice), findsOneWidget);
    });

    testWidgets('answered before: the saved answer shows, and says so', (
      tester,
    ) async {
      await pumpPractice(
        tester,
        StubPractice(items: [ready(m4)], answered: {q(1): 1}),
      );

      await tapInList(tester, option(q(1), 3));
      expect(
        find.text(
          '${he.practiceAnsweredBefore} '
          '${he.practiceFeedbackWrong('ג', shown('O(k)'))}',
        ),
        findsOneWidget,
      );
      expect(noteOf(q(1), 1, he.practiceYourChoice), findsOneWidget);
      expect(noteOf(q(1), 3, he.practiceYourChoice), findsNothing);
    });

    testWidgets('an answer that fails: a message, the question stays open', (
      tester,
    ) async {
      final practice = StubPractice(
        items: [ready(m4)],
        answerError: const DomainError(DomainErrorKind.network),
      );
      await pumpPractice(tester, practice);

      await tapInList(tester, option(q(1), 2));
      expect(inSnackBar(he.practiceAnswerFailed), findsOneWidget);
      expect(find.byType(AnswerFeedbackLine), findsNothing);

      practice.answerError = null;
      await tapInList(tester, option(q(1), 2));
      expect(find.text(he.practiceFeedbackCorrect), findsOneWidget);
    });

    testWidgets('a question that is gone says so', (tester) async {
      await pumpPractice(
        tester,
        StubPractice(
          items: [ready(m4)],
          answerError: const DomainError(DomainErrorKind.notFound),
        ),
      );
      await tapInList(tester, option(q(1), 0));
      expect(inSnackBar(he.practiceAnswerGone), findsOneWidget);
    });

    testWidgets('S-9 opened again: answers and the question are kept', (
      tester,
    ) async {
      final memory = PracticeMemory();
      final practice = StubPractice(items: [ready(m4)]);
      await pumpPractice(tester, practice, memory: memory);
      await tapInList(tester, option(q(1), 2));
      await tapInList(tester, find.byKey(nextKey));

      // Leave S-9 and come back.
      await tester.pumpWidget(const SizedBox());
      await pumpPractice(tester, practice, memory: memory);
      expect(find.text(he.practiceQuestionOf(2, 3)), findsOneWidget);
      expect(find.byType(AnswerFeedbackLine), findsNothing);

      await tapInList(tester, option(q(2), 1));
      await tapInList(tester, find.byKey(nextKey));
      await tapInList(tester, option(q(3), 2));
      expect(find.text(he.practiceScore(3, 3)), findsOneWidget);
      expect(practice.answers, hasLength(3));
    });

    testWidgets('questions that are not valid are left out', (tester) async {
      final valid = questionsOf(e4);
      final broken = PracticeQuestion(
        id: '$e4-broken',
        explanationId: e4,
        question: 'שאלה עם 3 תשובות בלבד',
        options: const ['א', 'ב', 'ג'],
        correct: 0,
      );
      await pumpPractice(
        tester,
        StubPractice(
          items: [ready(m4)],
          questionSnapshots: {
            e4: [
              Ready([valid[0], broken, valid[2]], sync: sync),
            ],
          },
        ),
      );
      expect(find.text(he.practiceQuestionOf(1, 2)), findsOneWidget);
      expect(find.text('שאלה עם 3 תשובות בלבד'), findsNothing);
    });

    testWidgets('fewer than 2 valid questions: the explanation only', (
      tester,
    ) async {
      await pumpPractice(
        tester,
        StubPractice(
          items: [ready(m4)],
          questionSnapshots: {
            e4: [
              Ready([questionsOf(e4).first], sync: sync),
            ],
          },
        ),
      );
      expect(find.text(he.practiceNoQuestions), findsOneWidget);
      expect(find.byType(AnswerOption), findsNothing);
      expect(find.text(shown(bodyOf(4))), findsOneWidget);
      expect(find.byKey(rateUpKey), findsOneWidget);
    });

    testWidgets('questions that fail to load: a message and "לנסות שוב"', (
      tester,
    ) async {
      final practice = StubPractice(
        items: [ready(m4)],
        questionSnapshots: {
          e4: [const Failed(DomainError(DomainErrorKind.network))],
        },
      );
      await pumpPractice(tester, practice);
      expect(find.text(he.practiceQuestionsFailed), findsOneWidget);
      // The explanation itself is still there.
      expect(find.text(shown(bodyOf(4))), findsOneWidget);

      await tapInList(tester, inCard(m4, find.text(he.retryAction)));
      expect(practice.practiceWatches[e4], 2);
      expect(find.text(he.practiceQuestionOf(1, 3)), findsOneWidget);
    });

    testWidgets('questions on their way: a quiet "loading" line', (
      tester,
    ) async {
      await pumpPractice(
        tester,
        StubPractice(
          items: [ready(m4)],
          questionSnapshots: {
            e4: [const Loading()],
          },
        ),
      );
      expect(inCard(m4, find.text(he.loadingLabel)), findsOneWidget);
      expect(find.byType(AnswerOption), findsNothing);
    });
  });

  group('rating (FR-18)', () {
    testWidgets('👍 is saved once and shown; 👎 changes it', (tester) async {
      final practice = StubPractice(items: [ready(m4)]);
      await pumpPractice(tester, practice);

      await tapInList(tester, find.byKey(rateUpKey));
      expect(practice.rates, [(e4, Rating.up)]);
      expect(rateButton(tester, rateUpKey).isSelected, isTrue);
      expect(rateButton(tester, rateDownKey).isSelected, isFalse);

      // The current choice again: nothing to save.
      await tapInList(tester, find.byKey(rateUpKey));
      expect(practice.rates, hasLength(1));

      await tapInList(tester, find.byKey(rateDownKey));
      expect(practice.rates, [(e4, Rating.up), (e4, Rating.down)]);
      expect(rateButton(tester, rateDownKey).isSelected, isTrue);
      expect(rateButton(tester, rateUpKey).isSelected, isFalse);
    });

    testWidgets('a saved rating comes back from the repository', (
      tester,
    ) async {
      await pumpPractice(
        tester,
        StubPractice(items: [ready(m4, rating: Rating.down)]),
      );
      await tester.ensureVisible(find.byKey(rateDownKey));
      expect(rateButton(tester, rateDownKey).isSelected, isTrue);
    });

    testWidgets('while saving both wait; a failed save says so', (
      tester,
    ) async {
      final practice = StubPractice(items: [ready(m4)])..gate = Completer();
      await pumpPractice(tester, practice);

      await tapInList(tester, find.byKey(rateUpKey));
      expect(rateButton(tester, rateUpKey).onPressed, isNull);
      expect(rateButton(tester, rateDownKey).onPressed, isNull);
      practice.gate!.complete();
      await settle(tester);
      expect(rateButton(tester, rateUpKey).isSelected, isTrue);

      practice
        ..gate = null
        ..rateError = const DomainError(DomainErrorKind.network);
      await tapInList(tester, find.byKey(rateDownKey));
      expect(inSnackBar(he.practiceRateFailed), findsOneWidget);
      expect(rateButton(tester, rateUpKey).isSelected, isTrue);
      expect(rateButton(tester, rateDownKey).isSelected, isFalse);
    });
  });

  group('failed explanation (US-5 error)', () {
    testWidgets('"לנסות שוב" asks once, then preparing, then the explanation', (
      tester,
    ) async {
      final practice = StubPractice(items: [failed(m9)])..gate = Completer();
      await pumpPractice(tester, practice);

      await tapInList(tester, find.byKey(retryKey));
      await tapInList(tester, find.byKey(retryKey));
      expect(practice.retries, [m9.id]);
      practice.gate!.complete();
      await settle(tester);
      expect(inCard(m9, find.text(he.practicePreparingTitle)), findsOne);
      expect(find.text(he.practiceFailedTitle), findsNothing);

      practice.setItem(ready(m9));
      await settle(tester);
      expect(inCard(m9, find.text(shown(bodyOf(9)))), findsOneWidget);
      expect(inCard(m9, find.byType(AnswerOption)), findsNWidgets(4));
    });

    for (final (kind, message) in [
      (DomainErrorKind.network, he.practiceRetryFailed),
      (DomainErrorKind.notFound, he.practiceRetryGone),
      (DomainErrorKind.invalidInput, he.practiceRetryUnavailable),
    ]) {
      testWidgets('a retry answered ${kind.name}: a message, the card stays', (
        tester,
      ) async {
        await pumpPractice(
          tester,
          StubPractice(items: [failed(m9)], retryError: DomainError(kind)),
        );
        await tapInList(tester, find.byKey(retryKey));
        expect(inSnackBar(message), findsOneWidget);
        expect(inCard(m9, find.text(he.practiceFailedTitle)), findsOneWidget);
        // The button is back for another try.
        final button = tester.widget<OutlinedButton>(
          find.descendant(
            of: find.byKey(retryKey),
            matching: find.byType(OutlinedButton),
          ),
        );
        expect(button.onPressed, isNotNull);
      });
    }

    testWidgets('"לחומרי ההרצאה" opens the lecture materials', (tester) async {
      final opened = await pumpPractice(
        tester,
        StubPractice(items: [failed(m9)]),
      );
      await tapInList(tester, find.text(he.practiceOpenMaterials));
      expect(opened.materials, 1);
    });

    testWidgets('a failed explanation leaves the others working', (
      tester,
    ) async {
      await pumpPractice(
        tester,
        StubPractice(items: [ready(m4), failed(m9)]),
        size: kTall,
      );
      expect(inCard(m9, find.text(he.practiceFailedTitle)), findsOneWidget);
      await tapInList(tester, option(q(1), 2));
      expect(find.text(he.practiceFeedbackCorrect), findsOneWidget);
    });
  });

  group('screen states', () {
    testWidgets('loading', (tester) async {
      await pumpPractice(
        tester,
        StubPractice(itemSnapshots: [const Loading()]),
      );
      expect(find.byType(AheadLoadingState), findsOneWidget);
      expect(find.byType(DemoModeNotice), findsNothing);
    });

    testWidgets('error: "לנסות שוב" asks again', (tester) async {
      final practice = StubPractice(
        items: [ready(m4)],
        itemSnapshots: [const Failed(DomainError(DomainErrorKind.network))],
      );
      await pumpPractice(tester, practice);
      expect(find.byType(AheadErrorState), findsOneWidget);
      expect(find.text(he.errorTitle), findsOneWidget);

      await tester.tap(find.text(he.retryAction));
      await settle(tester);
      expect(practice.explanationWatches, 2);
      expect(find.text(shown(bodyOf(4))), findsOneWidget);
    });

    testWidgets('no marks: the course page instead (US-5)', (tester) async {
      final opened = await pumpPractice(tester, StubPractice());
      expect(find.text(he.practiceEmptyTitle), findsOneWidget);
      expect(find.text(he.practiceEmptyBody), findsOneWidget);
      await tester.tap(find.text(he.practiceOpenCourse));
      expect(opened.courses, ['course-ds']);
    });

    testWidgets('no marks, a course the student has not imported: no link', (
      tester,
    ) async {
      await pumpPractice(
        tester,
        StubPractice(),
        courses: StubCourses(Empty(sync: sync)),
      );
      expect(find.text(he.practiceEmptyTitle), findsOneWidget);
      expect(find.text(he.practiceOpenCourse), findsNothing);
    });

    testWidgets('a lecture that is not the student\'s: nothing of it shows', (
      tester,
    ) async {
      await pumpPractice(
        tester,
        StubPractice(items: [ready(m4)]),
        lectures: StubLectures([
          const Failed(DomainError(DomainErrorKind.notFound)),
        ]),
      );
      expect(find.text(he.practiceNotFoundTitle), findsOneWidget);
      expect(find.text(he.practiceNotFoundBody), findsOneWidget);
      expect(find.text(shown(bodyOf(4))), findsNothing);
      expect(find.text(he.practiceOpenCourse), findsNothing);
    });

    testWidgets('the lecture still loading: the list shows, no header yet', (
      tester,
    ) async {
      await pumpPractice(
        tester,
        StubPractice(items: [ready(m4)]),
        lectures: StubLectures(),
      );
      expect(find.byType(PracticeHeader), findsNothing);
      expect(find.text(shown(bodyOf(4))), findsOneWidget);
    });

    testWidgets('"my courses" failed: the header without the course', (
      tester,
    ) async {
      await pumpPractice(
        tester,
        StubPractice(items: [ready(m4)]),
        courses: StubCourses(
          const Failed(DomainError(DomainErrorKind.network)),
        ),
      );
      expect(
        find.text(he.practiceHeaderLine(5, 'רשימות מקושרות')),
        findsOneWidget,
      );
      expect(find.text('מבני נתונים'), findsNothing);
    });

    testWidgets('offline: the banner, and the explanations still show', (
      tester,
    ) async {
      await pumpPractice(
        tester,
        StubPractice(items: [ready(m4)], offline: true),
      );
      expect(find.byType(AheadOfflineBanner), findsOneWidget);
      expect(find.text(shown(bodyOf(4))), findsOneWidget);
    });
  });

  group('accessibility (NFR-8)', () {
    testWidgets('ready, answered and failed: targets, labels, contrast', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpPractice(
        tester,
        StubPractice(items: [ready(m4), failed(m9), preparing(m15)]),
        size: kTall,
      );
      await checkGuidelines(tester);
      // After a wrong answer: the colored options and their notes.
      await tapInList(tester, option(q(1), 0));
      await checkGuidelines(tester);
      await tapInList(tester, find.byKey(nextKey));
      await tapInList(tester, option(q(2), 1));
      await tapInList(tester, find.byKey(nextKey));
      await tapInList(tester, option(q(3), 2));
      await tapInList(tester, find.byKey(rateUpKey));
      await checkGuidelines(tester);
      semantics.dispose();
    });

    testWidgets('empty, error and not found: targets, labels, contrast', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpPractice(tester, StubPractice());
      await checkGuidelines(tester);
      await pumpPractice(
        tester,
        StubPractice(
          itemSnapshots: [const Failed(DomainError(DomainErrorKind.unknown))],
        ),
      );
      await checkGuidelines(tester);
      await pumpPractice(
        tester,
        StubPractice(items: [ready(m4)]),
        lectures: StubLectures([
          const Failed(DomainError(DomainErrorKind.notFound)),
        ]),
      );
      await checkGuidelines(tester);
      semantics.dispose();
    });

    testWidgets('the result is read out at once (live region)', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpPractice(tester, StubPractice(items: [ready(m4)]));
      await tapInList(tester, option(q(1), 0));
      final message = he.practiceFeedbackWrong('ג', shown('O(k)'));
      final node = tester.getSemantics(find.bySemanticsLabel(message));
      expect(node.getSemanticsData().flagsCollection.isLiveRegion, isTrue);

      // The options say what they were, in words, and are no longer buttons.
      expect(
        tester.getSemantics(option(q(1), 0)),
        isSemantics(
          label:
              '${he.practiceOptionSemantics('א', 'O(1)')}. '
              '${he.practiceYourChoice}',
          isButton: false,
          hasTapAction: false,
        ),
      );
      expect(
        tester.getSemantics(option(q(1), 2)),
        isSemantics(
          label:
              '${he.practiceOptionSemantics('ג', 'O(k)')}. '
              '${he.practiceCorrectAnswer}',
        ),
      );
      semantics.dispose();
    });

    testWidgets('labels, headings and named buttons for screen readers', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpPractice(tester, StubPractice(items: [ready(m4)]));
      Finder heard(String text) =>
          find.bySemanticsLabel(RegExp(RegExp.escape(text)));
      // On the explanation (with the demo label) and on its questions.
      expect(heard(he.aiGeneratedSemantics), findsNWidgets(2));
      expect(heard(he.practiceDemoContentSemantics), findsOneWidget);
      // The explanation, the question and the rating are separate stops, in
      // the order they are shown.
      expect(find.bySemanticsLabel(shown(bodyOf(4))), findsOneWidget);
      final question = find.bySemanticsLabel(
        '${he.practiceQuestionOf(1, 3)}\n'
        'מה הסיבוכיות של גישה לאיבר ה-k ברשימה מקושרת?',
      );
      expect(question, findsOneWidget);
      // Read out again when "לשאלה הבאה" changes it.
      expect(
        tester.getSemantics(question).flagsCollection.isLiveRegion,
        isTrue,
      );
      expect(find.bySemanticsLabel(he.practiceRateQuestion), findsOneWidget);
      for (final text in [
        he.practiceHeaderLine(5, 'רשימות מקושרות'),
        he.practiceSlideTitle(4),
        he.practiceQuestionsHeader,
      ]) {
        expect(
          tester.getSemantics(find.text(text)).flagsCollection.isHeader,
          isTrue,
        );
      }
      await tester.ensureVisible(find.byKey(rateUpKey));
      expect(find.byTooltip(he.practiceRateUp), findsOneWidget);
      expect(find.byTooltip(he.practiceRateDown), findsOneWidget);
      semantics.dispose();
    });

    for (final size in [kPhoneSize, const Size(320, 640)]) {
      testWidgets('200% text at ${size.width.toInt()} px: nothing clipped', (
        tester,
      ) async {
        useTextScale(tester, 2);
        await pumpPractice(
          tester,
          StubPractice(items: [ready(m4), failed(m9), preparing(m15)]),
          size: size,
        );
        expect(tester.takeException(), isNull);
        await tapInList(tester, option(q(1), 0));
        expect(tester.takeException(), isNull);
        await tapInList(tester, find.byKey(nextKey));
        await tapInList(tester, option(q(2), 1));
        await tapInList(tester, find.byKey(nextKey));
        await tapInList(tester, option(q(3), 2));
        expect(find.text(he.practiceScore(2, 3)), findsOneWidget);
        await tester.scrollUntilVisible(find.byType(DemoModeNotice), 300);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('"לשאלה הבאה" brings the next question into view', (
      tester,
    ) async {
      useTextScale(tester, 2);
      await pumpPractice(tester, StubPractice(items: [ready(m4)]));
      await tapInList(tester, option(q(1), 0));
      await tapInList(tester, find.byKey(nextKey));
      await tester.pumpAndSettle();
      // Its start is on screen, below the app bar.
      final top = tester.getRect(find.text(he.practiceQuestionOf(2, 3))).top;
      expect(top, greaterThanOrEqualTo(kToolbarHeight));
      expect(top, lessThan(kPhoneSize.height / 2));
    });

    testWidgets('width 320 px: the cards fit', (tester) async {
      await pumpPractice(
        tester,
        StubPractice(items: [ready(m4), failed(m9)]),
        size: const Size(320, 640),
      );
      expect(tester.takeException(), isNull);
      await tapInList(tester, option(q(1), 0));
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('English (LTR) smoke test', (tester) async {
    await pumpPractice(
      tester,
      StubPractice(items: [ready(m4), failed(m9)]),
      locale: const Locale('en'),
      size: kTall,
    );
    expect(
      Directionality.of(tester.element(find.byType(PracticeHeader))),
      TextDirection.ltr,
    );
    expect(find.text(en.screenPractice), findsOneWidget);
    expect(find.text(en.practiceQuestionsHeader), findsOneWidget);
    expect(find.text(en.practiceFailedTitle), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    await tapInList(tester, option(q(1), 0));
    expect(
      find.text(en.practiceFeedbackWrong('C', shown('O(k)'))),
      findsOneWidget,
    );
  });

  group('course content keeps its own direction', () {
    TextDirection? directionOf(WidgetTester tester, String text) =>
        tester.widget<Text>(find.text(shown(text))).textDirection;

    testWidgets('Hebrew content in the English app reads right to left', (
      tester,
    ) async {
      await pumpPractice(
        tester,
        StubPractice(items: [ready(m4)]),
        locale: const Locale('en'),
        size: kTall,
      );
      expect(directionOf(tester, bodyOf(4)), TextDirection.rtl);
      expect(
        directionOf(tester, questionsOf(e4).first.question),
        TextDirection.rtl,
      );
      expect(directionOf(tester, 'O(log k)'), TextDirection.ltr);
    });

    testWidgets('English content in the Hebrew app reads left to right, '
        'and an option stays beside its letter', (tester) async {
      const body = 'To reach node k, walk past k nodes: O(k).';
      await pumpPractice(
        tester,
        StubPractice(
          items: [
            ExplanationItem(
              mark: m4,
              status: ExplanationStatus.ready,
              explanation: Explanation(id: e4, markId: m4.id, body: body),
            ),
          ],
        ),
        size: kTall,
      );
      expect(directionOf(tester, body), TextDirection.ltr);

      // O(log k) reads left to right, but sits beside ב, not across the row.
      final text = find.descendant(
        of: option(q(1), 1),
        matching: find.text(shown('O(log k)')),
      );
      final letter = find.descendant(
        of: option(q(1), 1),
        matching: find.text('ב'),
      );
      expect(tester.widget<Text>(text).textDirection, TextDirection.ltr);
      expect(tester.widget<Text>(text).textAlign, TextAlign.right);
      expect(
        tester.getRect(letter).left - tester.getRect(text).right,
        inInclusiveRange(0, 24),
      );
    });
  });

  group('isolateLtrRuns', () {
    String iso(String s) => '\u2066$s\u2069';

    test('formulas and Latin names are isolated whole', () {
      expect(isolateLtrRuns('O(k)'), iso('O(k)'));
      expect(isolateLtrRuns('O(log k)'), iso('O(log k)'));
      expect(isolateLtrRuns('O(k²)'), iso('O(k²)'));
      expect(isolateLtrRuns('Round Robin'), iso('Round Robin'));
      expect(
        isolateLtrRuns('כלומר O(k). מצד שני'),
        'כלומר ${iso('O(k)')}. מצד שני',
      );
      expect(isolateLtrRuns('בזמן O(1), בלי'), 'בזמן ${iso('O(1)')}, בלי');
      expect(isolateLtrRuns('מחסנית (stack)'), 'מחסנית ${iso('(stack)')}');
      expect(isolateLtrRuns("Dijkstra's"), iso("Dijkstra's"));
    });

    test('Hebrew, single letters and unmatched brackets stay as they are', () {
      for (final text in [
        'רשימה מקושרת',
        'לאיבר ה-k עוברים',
        'אחרי צומת p',
        'שקופית 4: הסבר',
        '(ראו שקופית 4)',
        '',
      ]) {
        expect(isolateLtrRuns(text), text);
      }
    });
  });

  group('PracticeMemory', () {
    test('one account at a time: another account starts empty', () {
      const feedback = AnswerFeedback(chosen: 1, correct: 1);
      PracticeMemory.forAccount('a').rememberAnswer('q', feedback);
      expect(PracticeMemory.forAccount('a').answerOf('q'), feedback);
      expect(PracticeMemory.forAccount('b').answerOf('q'), isNull);
      // Back to "a": its answers were dropped with the switch.
      expect(PracticeMemory.forAccount('a').answerOf('q'), isNull);
    });

    test('the question index stays within the questions', () {
      final memory = PracticeMemory()..rememberQuestionIndex('e', 5);
      expect(memory.questionIndexOf('e', 3), 2);
      expect(memory.questionIndexOf('other', 3), 0);
      expect(memory.questionIndexOf('e', 0), 0);
    });
  });
}
