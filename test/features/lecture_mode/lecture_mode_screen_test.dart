import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/auth/widgets/demo_mode_notice.dart';
import 'package:ahead/features/lecture_mode/lecture_mode_sections.dart';
import 'package:ahead/features/lecture_mode/slide_memory.dart';

import '../../helpers/pump_he.dart';
import 'lecture_mode_test_helpers.dart';

/// Marks made earlier in lecture 6: slide 8 at 10:24 and 12 at 10:41.
final List<TrackedMark> earlierMarks = [
  tracked(8, DateTime(2026, 12, 14, 10, 24)),
  tracked(12, DateTime(2026, 12, 14, 10, 41)),
];

String details(String time, String status) =>
    he.lectureModeMarkDetails(ltrIsolate(time), status);

/// The slide picker's number.
Finder pickerShows(int slide) =>
    find.descendant(of: find.byKey(pickerKey), matching: find.text('$slide'));

void main() {
  group('marking (FR-9, US-4, NFR-2)', () {
    testWidgets('header, slide picker, button, marks list and demo note', (
      tester,
    ) async {
      await pumpLectureMode(tester, marks: earlierMarks);

      expect(find.text(he.screenLectureMode), findsOneWidget);
      expect(find.text('מבני נתונים'), findsOneWidget);
      expect(
        find.text(he.lectureModeLectureLine(6, 'רקורסיה')),
        findsOneWidget,
      );
      expect(find.text(he.lectureModeLiveNow), findsOneWidget);
      expect(pickerShows(1), findsOneWidget);
      expect(find.text(he.lectureModeSlideOf(30)), findsOneWidget);
      expect(onButton(he.lectureModeMarkButton), findsOneWidget);

      // Newest first, with 24-hour times.
      final rows = tester
          .widgetList<AheadListTile>(find.byType(AheadListTile))
          .map((t) => '${t.title} | ${t.subtitle}')
          .toList();
      final newest =
          '${he.lectureModeMarkTitle(12)} | '
          '${details('10:41', he.lectureModeMarkSynced)}';
      final oldest =
          '${he.lectureModeMarkTitle(8)} | '
          '${details('10:24', he.lectureModeMarkSynced)}';
      expect(rows, [newest, oldest]);

      await tester.scrollUntilVisible(find.byType(DemoModeNotice), 200);
      expect(find.byKey(practiceKey), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(DemoModeNotice),
          matching: find.text(he.lectureModeDemoBody),
        ),
        findsOneWidget,
      );
    });

    testWidgets('one tap marks the chosen slide at once, with no dialog', (
      tester,
    ) async {
      final memory = SlideMemory()..remember('lecture-ds-6', 12);
      final stub = await pumpLectureMode(tester, memory: memory);
      expect(pickerShows(12), findsOneWidget);

      await tapMark(tester);
      // NFR-2: confirmed in the very next frame (0 ms of the 0.5 s budget).
      expect(stub.markCalls, [12]);
      expect(onButton(he.lectureModeMarked(12)), findsOneWidget);
      expect(inSnackBar(he.lectureModeMarked(12)), findsOneWidget);
      expect(find.byType(Dialog), findsNothing);
      expect(find.byType(AlertDialog), findsNothing);

      // The new mark is listed, waiting to be sent, until the backend has it.
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(he.lectureModeMarkTitle(12)), findsOneWidget);
      expect(find.textContaining(he.lectureModeMarkPending), findsOneWidget);
      stub.syncAll();
      await tester.pump();
      expect(find.textContaining(he.lectureModeMarkPending), findsNothing);
      expect(find.textContaining(he.lectureModeMarkSynced), findsOneWidget);

      // The button goes back to "לא הבנתי" after a moment.
      await tester.pump(const Duration(seconds: 2));
      expect(onButton(he.lectureModeMarkButton), findsOneWidget);
    });

    testWidgets('a double tap within 10 s gives one mark and a gentle note', (
      tester,
    ) async {
      final stub = await pumpLectureMode(tester);
      await tapMark(tester);
      await tester.pump(const Duration(milliseconds: 300));
      await tapMark(tester);
      await tester.pump(const Duration(milliseconds: 300));

      expect(stub.markCalls, [1, 1]);
      expect(stub.marks, hasLength(1));
      expect(find.text(he.lectureModeMarkTitle(1)), findsOneWidget);
      expect(inSnackBar(he.lectureModeDuplicate), findsOneWidget);
      // The first mark can still be undone from the new snackbar.
      expect(find.byKey(undoKey), findsOneWidget);
    });

    testWidgets('a tap while a mark is on its way sends nothing more', (
      tester,
    ) async {
      final stub = await pumpLectureMode(tester);
      stub.gate = Completer<void>();
      await tapMark(tester);
      await tapMark(tester);
      expect(stub.markCalls, [1]);

      stub.gate?.complete();
      await tester.pump();
      expect(stub.marks, hasLength(1));
      expect(onButton(he.lectureModeMarked(1)), findsOneWidget);
    });

    testWidgets('another slide after a mark is a new mark', (tester) async {
      final stub = await pumpLectureMode(tester);
      await tapMark(tester);
      await tester.tap(find.byKey(nextKey));
      await tester.pump();
      await tapMark(tester);
      expect(stub.markCalls, [1, 2]);
      expect(stub.marks, hasLength(2));
      expect(inSnackBar(he.lectureModeMarked(2)), findsOneWidget);
    });

    testWidgets('undo within 10 s removes the mark and says so', (
      tester,
    ) async {
      final stub = await pumpLectureMode(tester);
      await tapMark(tester);
      await tester.pump(const Duration(seconds: 3));
      expect(find.byKey(undoKey), findsOneWidget);

      await tester.tap(find.byKey(undoKey));
      await tester.pump();
      await tester.pump();
      expect(stub.undoCalls, hasLength(1));
      expect(stub.marks, isEmpty);
      expect(inSnackBar(he.lectureModeUndone(1)), findsOneWidget);
      expect(find.text(he.lectureModeNoMarks), findsOneWidget);
      expect(onButton(he.lectureModeMarkButton), findsOneWidget);
    });

    testWidgets('the countdown runs down and "ביטול" leaves after 10 s', (
      tester,
    ) async {
      await pumpLectureMode(tester);
      await tapMark(tester);
      Finder seconds(int n) => find.descendant(
        of: find.byType(UndoCountdown),
        matching: find.text('$n'),
      );
      expect(seconds(10), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      expect(seconds(6), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 5900));
      expect(seconds(1), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pumpAndSettle();
      expect(find.byKey(undoKey), findsNothing);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('undo that comes too late: a clear note, the mark stays', (
      tester,
    ) async {
      final stub = await pumpLectureMode(
        tester,
        undoError: const DomainError(DomainErrorKind.undoExpired),
      );
      await tapMark(tester);
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.byKey(undoKey));
      await tester.pump();
      await tester.pump();
      expect(inSnackBar(he.lectureModeUndoExpired(10)), findsOneWidget);
      expect(stub.marks, hasLength(1));
      expect(find.text(he.lectureModeMarkTitle(1)), findsOneWidget);
    });

    testWidgets('undo of a mark that is gone, or failing: says so', (
      tester,
    ) async {
      final stub = await pumpLectureMode(
        tester,
        undoError: const DomainError(DomainErrorKind.notFound),
      );
      await tapMark(tester);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byKey(undoKey));
      await tester.pump();
      await tester.pump();
      expect(inSnackBar(he.lectureModeUndoGone), findsOneWidget);

      stub.undoError = const DomainError(DomainErrorKind.unknown);
      await tester.tap(find.byKey(nextKey));
      await tester.pump();
      await tapMark(tester);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byKey(undoKey));
      await tester.pump();
      await tester.pump();
      expect(inSnackBar(he.lectureModeUndoFailed), findsOneWidget);
    });

    testWidgets('a slide outside the lecture, or a failed save: says so', (
      tester,
    ) async {
      final stub = await pumpLectureMode(
        tester,
        markError: const DomainError(DomainErrorKind.invalidInput),
      );
      await tapMark(tester);
      expect(inSnackBar(he.lectureModeInvalidSlide), findsOneWidget);
      expect(onButton(he.lectureModeMarkButton), findsOneWidget);

      stub.markError = const DomainError(DomainErrorKind.unknown);
      await tapMark(tester);
      expect(inSnackBar(he.lectureModeMarkFailed), findsOneWidget);
      expect(stub.marks, isEmpty);
    });
  });

  group('slide picker (S-8)', () {
    testWidgets('previous and next stay within 1…slideCount', (tester) async {
      await pumpLectureMode(
        tester,
        lives: [
          Ready(
            LiveLecture(
              lecture: noa.dsLecture6,
              courseName: 'מבני נתונים',
              slideCount: 2,
            ),
            sync: sync,
          ),
        ],
      );
      IconButton button(Key key) => tester.widget<IconButton>(find.byKey(key));
      expect(button(prevKey).onPressed, isNull);
      await tester.tap(find.byKey(nextKey));
      await tester.pump();
      expect(pickerShows(2), findsOneWidget);
      expect(button(nextKey).onPressed, isNull);
      await tester.tap(find.byKey(prevKey));
      await tester.pump();
      expect(pickerShows(1), findsOneWidget);
    });

    testWidgets('it reopens on the last chosen slide', (tester) async {
      final memory = SlideMemory();
      await pumpLectureMode(tester, memory: memory);
      expect(pickerShows(1), findsOneWidget);
      for (var i = 0; i < 4; i++) {
        await tester.tap(find.byKey(nextKey));
        await tester.pump();
      }
      expect(pickerShows(5), findsOneWidget);

      // Leave lecture mode and come back.
      await tester.pumpWidget(const SizedBox());
      await pumpLectureMode(tester, memory: memory);
      expect(pickerShows(5), findsOneWidget);
    });

    testWidgets('a one-slide lecture has no slider', (tester) async {
      await pumpLectureMode(
        tester,
        lives: [
          Ready(
            LiveLecture(
              lecture: noa.dsLecture6,
              courseName: 'מבני נתונים',
              slideCount: 1,
            ),
            sync: sync,
          ),
        ],
      );
      expect(find.byType(Slider), findsNothing);
      expect(pickerShows(1), findsOneWidget);
    });
  });

  group('every state of the live lecture (Snapshot)', () {
    testWidgets('loading', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpLectureMode(tester, lives: const []);
      expect(find.byType(AheadLoadingState), findsOneWidget);
      expect(find.bySemanticsLabel(he.loadingLabel), findsOneWidget);
      expect(find.byKey(markKey), findsNothing);
      semantics.dispose();
    });

    testWidgets('empty: "אין הרצאה כרגע" with an explanation', (tester) async {
      await pumpLectureMode(tester, lives: [Empty(sync: sync)]);
      expect(find.text(he.lectureModeNoLectureTitle), findsOneWidget);
      expect(find.text(he.lectureModeNoLectureBody), findsOneWidget);
      expect(find.byKey(markKey), findsNothing);
    });

    testWidgets('failed: "try again" loads again', (tester) async {
      final stub = await pumpLectureMode(
        tester,
        lives: [
          const Failed(DomainError(DomainErrorKind.network)),
          Ready(ds6, sync: sync),
        ],
      );
      expect(find.byType(AheadErrorState), findsOneWidget);
      await tester.tap(find.text(he.retryAction));
      await tester.pump();
      await tester.pump();
      expect(stub.liveWatches, 2);
      expect(find.byKey(markKey), findsOneWidget);
    });

    testWidgets('offline: the bar with the last update; marking works', (
      tester,
    ) async {
      final stub = await pumpLectureMode(
        tester,
        lives: [
          Ready(
            ds6,
            sync: SyncInfo(
              lastUpdated: DateTime(2026, 12, 14, 10, 5),
              isOffline: true,
            ),
          ),
        ],
      );
      expect(
        find.text(he.offlineLastUpdated(ltrIsolate('10:05'))),
        findsOneWidget,
      );
      await tapMark(tester);
      expect(stub.marks.single.sync, MarkSync.pending);
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.textContaining(he.lectureModeMarkPending), findsOneWidget);
    });

    testWidgets('the marks fail to load: a note and retry; marking works', (
      tester,
    ) async {
      final stub = await pumpLectureMode(
        tester,
        marksSnapshots: [const Failed(DomainError(DomainErrorKind.unknown))],
      );
      expect(find.text(he.lectureModeMarksFailed), findsOneWidget);
      await tester.tap(find.text(he.retryAction));
      await tester.pump();
      await tester.pump();
      expect(stub.marksWatches, 2);
      expect(find.text(he.lectureModeNoMarks), findsOneWidget);
      await tapMark(tester);
      expect(stub.marks, hasLength(1));
    });
  });

  group('the lecture ends while the screen is open', () {
    testWidgets('Empty after the lecture: "ההרצאה הסתיימה" → explanations', (
      tester,
    ) async {
      final stub = await pumpLectureMode(tester, marks: earlierMarks);
      stub.pushLive(Empty(sync: sync));
      await tester.pump();
      await tester.pump();

      expect(find.text(he.lectureModeEndedTitle), findsOneWidget);
      expect(
        find.text(he.lectureModeEndedBody('מבני נתונים', 6)),
        findsOneWidget,
      );
      expect(find.byKey(markKey), findsNothing);
      // What was marked is still listed.
      expect(find.text(he.lectureModeMarkTitle(12)), findsOneWidget);
      await tester.tap(find.byKey(practiceKey));
      expect(stub.practiceOpened, [ds6.lecture.id]);
    });

    testWidgets('the next lecture goes live: ended, and a way to it', (
      tester,
    ) async {
      final stub = await pumpLectureMode(tester);
      stub.pushLive(Ready(os4, sync: sync));
      await tester.pump();
      await tester.pump();
      expect(find.text(he.lectureModeEndedTitle), findsOneWidget);
      // The explanations are those of the lecture that ended, not the next.
      await tester.tap(find.byKey(practiceKey));
      expect(stub.practiceOpened, [ds6.lecture.id]);

      await tester.tap(find.text(he.lectureModeGoToLiveLecture));
      await tester.pump();
      await tester.pump();
      expect(find.text('מערכות הפעלה'), findsOneWidget);
      expect(find.text(he.lectureModeSlideOf(26)), findsOneWidget);
      expect(find.byKey(markKey), findsOneWidget);
    });

    testWidgets('the same lecture is live again: marking comes back', (
      tester,
    ) async {
      // Ready(ds6) → Empty → Ready(ds6).
      final stub = await pumpLectureMode(tester, marks: earlierMarks);
      stub.pushLive(Empty(sync: sync));
      await tester.pump();
      await tester.pump();
      expect(find.text(he.lectureModeEndedTitle), findsOneWidget);

      stub.pushLive(Ready(ds6, sync: sync));
      await tester.pump();
      await tester.pump();
      expect(find.text(he.lectureModeEndedTitle), findsNothing);
      expect(find.byKey(markKey), findsOneWidget);
      // Its marks are still listed, and a tap marks again.
      expect(find.text(he.lectureModeMarkTitle(12)), findsOneWidget);
      await tapMark(tester);
      expect(stub.markCalls, hasLength(1));
    });

    testWidgets('the next lecture, then the same one again: no stale way', (
      tester,
    ) async {
      // Ready(ds6) → Ready(os4) → Ready(ds6): the way to lecture 4 goes.
      final stub = await pumpLectureMode(tester);
      stub.pushLive(Ready(os4, sync: sync));
      await tester.pump();
      await tester.pump();
      expect(find.text(he.lectureModeGoToLiveLecture), findsOneWidget);

      stub.pushLive(Ready(ds6, sync: sync));
      await tester.pump();
      await tester.pump();
      expect(find.text(he.lectureModeEndedTitle), findsNothing);
      expect(find.text(he.lectureModeGoToLiveLecture), findsNothing);
      expect(find.text('מבני נתונים'), findsOneWidget);
      expect(find.text(he.lectureModeSlideOf(30)), findsOneWidget);
      expect(find.byKey(markKey), findsOneWidget);
    });

    testWidgets('a mark answered "not found": ended, and not saved', (
      tester,
    ) async {
      final stub = await pumpLectureMode(
        tester,
        markError: const DomainError(DomainErrorKind.notFound),
      );
      await tapMark(tester);
      expect(find.text(he.lectureModeEndedTitle), findsOneWidget);
      expect(inSnackBar(he.lectureModeEndedNotSaved), findsOneWidget);
      expect(stub.marks, isEmpty);
    });

    testWidgets('"undo" of the old lecture leaves when switching', (
      tester,
    ) async {
      final stub = await pumpLectureMode(tester);
      await tapMark(tester);
      stub.pushLive(Ready(os4, sync: sync));
      await tester.pump();
      await tester.tap(find.text(he.lectureModeGoToLiveLecture));
      await tester.pump();
      await tester.pump();
      expect(find.byKey(undoKey), findsNothing);
    });
  });

  testWidgets('"להסברים ולתרגול" opens explanations and practice', (
    tester,
  ) async {
    final stub = await pumpLectureMode(tester);
    await tester.scrollUntilVisible(find.byKey(practiceKey), 200);
    await tester.tap(find.byKey(practiceKey));
    expect(stub.practiceOpened, [ds6.lecture.id]);
  });

  group('accessibility (NFR-8)', () {
    Future<void> checkGuidelines(WidgetTester tester) async {
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }

    testWidgets('marking: tap targets, labels and contrast', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpLectureMode(tester, marks: earlierMarks);
      await checkGuidelines(tester);
      await tester.scrollUntilVisible(find.byType(DemoModeNotice), 200);
      await checkGuidelines(tester);
      semantics.dispose();
    });

    testWidgets('no lecture, error and ended: tap targets, labels, contrast', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpLectureMode(tester, lives: [Empty(sync: sync)]);
      await checkGuidelines(tester);
      await pumpLectureMode(
        tester,
        lives: [const Failed(DomainError(DomainErrorKind.network))],
      );
      await checkGuidelines(tester);
      final stub = await pumpLectureMode(tester, marks: earlierMarks);
      stub.pushLive(Ready(os4, sync: sync));
      await tester.pump();
      await tester.pump();
      await checkGuidelines(tester);
      semantics.dispose();
    });

    testWidgets('the big button: 48×48 at least, Hebrew label with the slide', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      final memory = SlideMemory()..remember('lecture-ds-6', 12);
      await pumpLectureMode(tester, memory: memory);
      final size = tester.getSize(find.byKey(markKey));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
      expect(
        tester.getSemantics(find.byKey(markKey)),
        isSemantics(
          label: he.lectureModeMarkSemantics(12),
          isButton: true,
          hasTapAction: true,
        ),
      );
      for (final key in [prevKey, nextKey]) {
        expect(tester.getSize(find.byKey(key)).width, greaterThanOrEqualTo(48));
      }
      semantics.dispose();
    });

    testWidgets('screen readers hear the slide whenever it changes', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpLectureMode(tester);
      await tester.tap(find.byKey(nextKey));
      await tester.pump();
      final node = tester.getSemantics(
        find.bySemanticsLabel(he.lectureModeSlideValue(2, 30)),
      );
      expect(node.getSemanticsData().flagsCollection.isLiveRegion, isTrue);
      // Icon-only buttons are named in Hebrew (read as their tooltip).
      expect(find.byTooltip(he.lectureModePreviousSlide), findsOneWidget);
      expect(find.byTooltip(he.lectureModeNextSlide), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('screen readers hear the mark and the undo window', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpLectureMode(tester);
      await tapMark(tester);
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        find.bySemanticsLabel(
          '${he.lectureModeMarked(1)}. ${he.lectureModeUndoHint(10)}',
        ),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel(he.lectureModeUndo), findsOneWidget);
      semantics.dispose();
    });

    testWidgets('course name is a heading for screen readers', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpLectureMode(tester);
      final node = tester.getSemantics(find.text('מבני נתונים'));
      expect(node.flagsCollection.isHeader, isTrue);
      semantics.dispose();
    });

    testWidgets('reduced motion: the confirmation appears without animation', (
      tester,
    ) async {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await pumpLectureMode(tester);
      final switcher = tester.widget<AnimatedSwitcher>(
        find.descendant(
          of: find.byKey(markKey),
          matching: find.byType(AnimatedSwitcher),
        ),
      );
      expect(switcher.duration, Duration.zero);
      await tapMark(tester);
      await tester.pump();
      expect(onButton(he.lectureModeMarked(1)), findsOneWidget);
      expect(onButton(he.lectureModeMarkButton), findsNothing);
    });

    for (final size in [kPhoneSize, const Size(320, 640)]) {
      testWidgets('200% text at ${size.width.toInt()} px: nothing clipped', (
        tester,
      ) async {
        useTextScale(tester, 2);
        final stub = await pumpLectureMode(
          tester,
          size: size,
          marks: earlierMarks,
        );
        expect(tester.takeException(), isNull);
        await tapMark(tester);
        await tester.pump(const Duration(milliseconds: 500));
        expect(tester.takeException(), isNull);
        await tester.scrollUntilVisible(find.byType(DemoModeNotice), 200);
        expect(tester.takeException(), isNull);

        stub.pushLive(Ready(os4, sync: sync));
        await tester.pump();
        await tester.pump();
        expect(tester.takeException(), isNull);
        await tester.scrollUntilVisible(find.byType(DemoModeNotice), 200);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('320 px at normal text: nothing clipped', (tester) async {
      await pumpLectureMode(
        tester,
        size: const Size(320, 568),
        marks: earlierMarks,
      );
      expect(tester.takeException(), isNull);
      await tapMark(tester);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.scrollUntilVisible(find.byType(DemoModeNotice), 200);
      expect(tester.takeException(), isNull);
    });
  });

  testWidgets('English (LTR) smoke test', (tester) async {
    await pumpLectureMode(tester, locale: const Locale('en'));
    expect(find.text(en.screenLectureMode), findsOneWidget);
    expect(onButton(en.lectureModeMarkButton), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byKey(markKey))),
      TextDirection.ltr,
    );
    await tapMark(tester);
    expect(inSnackBar(en.lectureModeMarked(1)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('every lectureMode key exists in Hebrew and English', () {
    expect(he.lectureModeMarkButton, 'לא הבנתי');
    expect(he.lectureModeDuplicate, 'כבר סימנת את השקופית הזו');
    expect(he.lectureModeNoLectureTitle, 'אין הרצאה כרגע');
    expect(he.lectureModeOpenPractice, 'להסברים ולתרגול');
    expect(en.lectureModeMarkButton, isNot(he.lectureModeMarkButton));
  });

  test('the slide memory stays within the lecture', () {
    final memory = SlideMemory()..remember('l', 40);
    expect(memory.slideFor('l', 30), 30);
    expect(memory.slideFor('other', 30), 1);
    expect(memory.slideFor('l', 0), 1);
  });
}
