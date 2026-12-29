import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/data/fake/fake.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/lecture_prep/lecture_prep_screen.dart';
import 'package:ahead/features/lecture_prep/lecture_prep_sections.dart';

import '../../helpers/pump_he.dart';

final AppLocalizations he = lookupAppLocalizations(const Locale('he'));

/// Monday 14.12.2026, 08:30: "מבני נתונים" lecture 6 (רקורסיה) is today at
/// 10:00 and its summary is ready (Noa scenario).
final DateTime kNow = DateTime(2026, 12, 14, 8, 30);
DateTime clock() => kNow;
final NoaScenario noa = NoaScenario(kNow);

Lecture lecture(String id) => noa.lectures.firstWhere((l) => l.id == id);
LectureSummary summaryOf(String id) => noa.summaries[id]!;

const String ds6 = 'lecture-ds-6';
const String os4 = 'lecture-os-4';
const String os5 = 'lecture-os-5';
const String os3 = 'lecture-os-3';
const String ds5 = 'lecture-ds-5';

final SyncInfo sync = SyncInfo(lastUpdated: kNow);

/// Noa's two courses, as `watchMyCourses` shows them after M2's import.
const List<Course> noaCourses = [
  Course(id: 'course-ds', moodleId: 'm-ds', name: 'מבני נתונים'),
  Course(id: 'course-os', moodleId: 'm-os', name: 'מערכות הפעלה'),
];

/// Test-only [CoursesRepository]: one fixed snapshot of "my courses".
class StubCourses implements CoursesRepository {
  StubCourses([this.courses = noaCourses]);

  final List<Course> courses;

  @override
  Stream<Snapshot<List<Course>>> watchMyCourses() => Stream.value(
    courses.isEmpty ? Empty(sync: sync) : Ready(courses, sync: sync),
  );

  @override
  Stream<Snapshot<CoursePage>> watchCoursePage(String courseId) =>
      const Stream.empty();
}

/// Test-only [LecturesRepository] (the demo fake has no failure modes, and
/// lib/data/fake is Maya's): fixed snapshots, one per watch call (the last
/// one repeats), and `rateSummary` answered with [rateResult] or held until
/// [gate] completes.
class StubLectures implements LecturesRepository {
  StubLectures({
    required this.lectures,
    required this.summary,
    this.materials,
    this.rateResult = const Ok(null),
  });

  /// Lecture snapshots, one per `watchLecture` call. Null: never emits.
  final List<Snapshot<Lecture>>? lectures;
  final Snapshot<LectureSummary> summary;
  final Snapshot<List<CourseMaterial>>? materials;
  final Result<void> rateResult;
  Completer<void>? gate;
  var lectureWatches = 0;
  final rates = <(String, Rating)>[];

  @override
  Stream<Snapshot<Lecture>> watchLecture(String lectureId) {
    final list = lectures;
    if (list == null) return StreamController<Snapshot<Lecture>>().stream;
    final i = lectureWatches < list.length ? lectureWatches : list.length - 1;
    lectureWatches++;
    return Stream.value(list[i]);
  }

  @override
  Stream<Snapshot<LectureSummary>> watchSummary(String lectureId) =>
      Stream.value(summary);

  @override
  Stream<Snapshot<List<CourseMaterial>>> watchMaterials(String lectureId) =>
      Stream.value(materials ?? Empty(sync: sync));

  @override
  Future<Result<void>> rateSummary(String summaryId, Rating rating) async {
    rates.add((summaryId, rating));
    await gate?.future;
    return rateResult;
  }
}

/// A stub showing Noa's [lectureId] with [summary] (default: the scenario's).
StubLectures stubFor(
  String lectureId, {
  LectureSummary? summary,
  Result<void> rateResult = const Ok(null),
}) {
  final materials = noa.materials[lectureId] ?? const [];
  return StubLectures(
    lectures: [Ready(lecture(lectureId), sync: sync)],
    summary: Ready(summary ?? summaryOf(lectureId), sync: sync),
    materials: materials.isEmpty
        ? Empty(sync: sync)
        : Ready(materials, sync: sync),
    rateResult: rateResult,
  );
}

FakeLecturesRepository fakeLectures() =>
    FakeLecturesRepository(clock: clock, latency: Duration.zero);

Widget screen(
  String lectureId,
  LecturesRepository lectures, {
  CoursesRepository? courses,
  VoidCallback? onOpenLectureMode,
}) => LecturePrepScreen(
  lectureId: lectureId,
  lectures: lectures,
  courses: courses ?? StubCourses(),
  onOpenLectureMode: onOpenLectureMode ?? () {},
  clock: clock,
);

Future<void> pumpPrep(
  WidgetTester tester,
  String lectureId,
  LecturesRepository lectures, {
  CoursesRepository? courses,
  VoidCallback? onOpenLectureMode,
  bool settle = true,
}) async {
  usePhoneView(tester);
  await pumpScreenHe(
    tester,
    screen(
      lectureId,
      lectures,
      courses: courses,
      onOpenLectureMode: onOpenLectureMode,
    ),
  );
  if (settle) await tester.pumpAndSettle();
}

/// The "מצב הרצאה" button at the end of the summary (S-8, FR-8).
Finder get lectureModeButton =>
    find.widgetWithText(OutlinedButton, he.lecturePrepLectureMode);

/// Summary part headings (FR-7).
List<String> get partHeadings => [
  he.lecturePrepPrevious,
  he.lecturePrepTodayPart,
  he.lecturePrepLink,
];

/// A rating button, found by its Hebrew label (its icon changes when
/// selected).
Finder rateButton(Rating rating) => find.ancestor(
  of: find.byTooltip(
    rating == Rating.up ? he.lecturePrepRateUp : he.lecturePrepRateDown,
  ),
  matching: find.byType(IconButton),
);

bool isSelected(WidgetTester tester, Rating rating) =>
    tester.widget<IconButton>(rateButton(rating)).isSelected ?? false;

bool isEnabled(WidgetTester tester, Rating rating) =>
    tester.widget<IconButton>(rateButton(rating)).onPressed != null;

void main() {
  group('ready summary (US-D3-1, FR-7)', () {
    testWidgets('header, three parts, sample label, materials, lecture mode', (
      tester,
    ) async {
      await pumpPrep(tester, ds6, fakeLectures());
      final ds = summaryOf(ds6);

      expect(find.text(he.screenSummary), findsOneWidget);
      expect(
        find.text(he.lecturePrepHeader('מבני נתונים', 6, 'רקורסיה')),
        findsOneWidget,
      );
      expect(
        find.text(
          '${he.lecturePrepWhen(he.lecturePrepToday, ltrIsolate('10:00'))}'
          ' · חדר 204',
        ),
        findsOneWidget,
      );
      for (final heading in partHeadings) {
        expect(find.text(heading), findsOneWidget);
      }
      expect(find.text(ds.previous!), findsOneWidget);
      expect(find.text(ds.today!), findsOneWidget);
      expect(find.text(ds.link!), findsOneWidget);

      // Sprint 01 text is a hand-written sample: never the AI label.
      expect(find.text(he.lecturePrepSampleLabel), findsOneWidget);
      expect(find.byType(AiGeneratedLabel), findsNothing);
      expect(find.text(he.aiGeneratedLabel), findsNothing);

      expect(rateButton(Rating.up), findsOneWidget);
      expect(rateButton(Rating.down), findsOneWidget);

      await tester.scrollUntilVisible(lectureModeButton, 200);
      expect(find.text(he.lecturePrepMaterialsHeader), findsOneWidget);
      expect(find.text('מצגת הרצאה 6'), findsOneWidget);
      expect(
        find.text(he.lecturePrepMaterialUpdated(ltrIsolate('13.12'))),
        findsOneWidget,
      );
      final lectureMode = tester.widget<OutlinedButton>(lectureModeButton);
      expect(lectureMode.onPressed, isNotNull);
    });

    testWidgets('"מצב הרצאה" opens lecture mode (S-8), once per tap', (
      tester,
    ) async {
      var opened = 0;
      await pumpPrep(
        tester,
        ds6,
        fakeLectures(),
        onOpenLectureMode: () => opened++,
      );
      await tester.scrollUntilVisible(lectureModeButton, 200);
      await tester.tap(lectureModeButton);
      await tester.pumpAndSettle();
      expect(opened, 1);
    });

    testWidgets('without imported courses the header leaves out the course', (
      tester,
    ) async {
      await pumpPrep(
        tester,
        ds6,
        fakeLectures(),
        courses: StubCourses(const []),
      );
      expect(
        find.text(he.lecturePrepHeaderNoCourse(6, 'רקורסיה')),
        findsOneWidget,
      );
      expect(find.textContaining('מבני נתונים'), findsNothing);
    });

    testWidgets('loading shows a spinner labelled "טוען…"', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpPrep(
        tester,
        ds6,
        StubLectures(
          lectures: null,
          summary: Ready(summaryOf(ds6), sync: sync),
        ),
        settle: false,
      );
      expect(find.byType(AheadLoadingState), findsOneWidget);
      expect(find.bySemanticsLabel(he.loadingLabel), findsOneWidget);
      expect(find.text(he.lecturePrepPrevious), findsNothing);
      semantics.dispose();
    });

    testWidgets('an AI summary shows the AI label, not the sample label', (
      tester,
    ) async {
      final ds = summaryOf(ds6);
      final ai = LectureSummary(
        id: ds.id,
        lectureId: ds.lectureId,
        status: ds.status,
        previous: ds.previous,
        today: ds.today,
        link: ds.link,
      );
      await pumpPrep(tester, ds6, stubFor(ds6, summary: ai));
      expect(find.byType(AiGeneratedLabel), findsOneWidget);
      expect(find.text(he.lecturePrepSampleLabel), findsNothing);
    });

    testWidgets('summary text is shown as plain text, never as markup', (
      tester,
    ) async {
      const markup = '<b>רקורסיה</b> **חשוב** [קישור](https://example.com)';
      final ds = summaryOf(ds6);
      final summary = LectureSummary(
        id: ds.id,
        lectureId: ds.lectureId,
        status: SummaryStatus.ready,
        origin: SummaryOrigin.sample,
        previous: ds.previous,
        today: markup,
        link: ds.link,
      );
      await pumpPrep(tester, ds6, stubFor(ds6, summary: summary));
      expect(find.text(markup), findsOneWidget);
    });
  });

  group('rating (US-D3-3, FR-18)', () {
    testWidgets('👍 is saved and selected; 👎 replaces it', (tester) async {
      final semantics = tester.ensureSemantics();
      final repo = fakeLectures();
      await pumpPrep(tester, ds6, repo);
      expect(isSelected(tester, Rating.up), isFalse);
      expect(isSelected(tester, Rating.down), isFalse);

      await tester.tap(rateButton(Rating.up));
      await tester.pumpAndSettle();
      expect(isSelected(tester, Rating.up), isTrue);
      expect(isSelected(tester, Rating.down), isFalse);
      // Screen readers hear the choice as selected, with a Hebrew label.
      final up = tester.getSemantics(find.byTooltip(he.lecturePrepRateUp));
      expect(up.flagsCollection.isSelected, Tristate.isTrue);
      final down = tester.getSemantics(find.byTooltip(he.lecturePrepRateDown));
      expect(down.flagsCollection.isSelected, Tristate.isFalse);

      await tester.tap(rateButton(Rating.down));
      await tester.pumpAndSettle();
      expect(isSelected(tester, Rating.up), isFalse);
      expect(isSelected(tester, Rating.down), isTrue);

      final stored = await tester.runAsync(
        () => repo.watchSummary(ds6).firstWhere((s) => s is Ready),
      );
      expect((stored! as Ready<LectureSummary>).data.myRating, Rating.down);
      semantics.dispose();
    });

    testWidgets('the rating is still selected after leaving and returning', (
      tester,
    ) async {
      final repo = fakeLectures();
      await pumpPrep(tester, ds6, repo);
      await tester.tap(rateButton(Rating.up));
      await tester.pumpAndSettle();

      await tester.pumpWidget(const SizedBox());
      await pumpPrep(tester, ds6, repo);
      expect(isSelected(tester, Rating.up), isTrue);
    });

    testWidgets('a double tap sends one request; buttons wait for the save', (
      tester,
    ) async {
      final repo = stubFor(ds6)..gate = Completer<void>();
      await pumpPrep(tester, ds6, repo);

      await tester.tap(rateButton(Rating.up));
      await tester.pump();
      await tester.tap(rateButton(Rating.up), warnIfMissed: false);
      await tester.tap(rateButton(Rating.down), warnIfMissed: false);
      await tester.pump();
      expect(repo.rates, [('summary-ds-6', Rating.up)]);
      expect(isEnabled(tester, Rating.up), isFalse);
      expect(isEnabled(tester, Rating.down), isFalse);
      expect(isSelected(tester, Rating.up), isTrue);

      repo.gate!.complete();
      await tester.pumpAndSettle();
      expect(isEnabled(tester, Rating.up), isTrue);
      expect(isSelected(tester, Rating.up), isTrue);
      expect(repo.rates, hasLength(1));
    });

    testWidgets('a failed save keeps the previous choice and says so', (
      tester,
    ) async {
      final rated = summaryOf(ds6).copyWith(myRating: Rating.up);
      final repo = stubFor(
        ds6,
        summary: rated,
        rateResult: const Err(DomainError(DomainErrorKind.network)),
      );
      await pumpPrep(tester, ds6, repo);
      expect(isSelected(tester, Rating.up), isTrue);

      await tester.tap(rateButton(Rating.down));
      await tester.pumpAndSettle();
      expect(repo.rates, [('summary-ds-6', Rating.down)]);
      expect(find.text(he.lecturePrepRateSaveFailed), findsOneWidget);
      expect(isSelected(tester, Rating.up), isTrue);
      expect(isSelected(tester, Rating.down), isFalse);
      expect(isEnabled(tester, Rating.down), isTrue);
    });
  });

  group('no summary yet (US-D3-2, US-3)', () {
    testWidgets('preparing: message and original materials, no rating', (
      tester,
    ) async {
      await pumpPrep(tester, os4, fakeLectures());
      expect(
        find.text(he.lecturePrepHeader('מערכות הפעלה', 4, 'תזמון תהליכים')),
        findsOneWidget,
      );
      expect(find.text(he.lecturePrepPreparingTitle), findsOneWidget);
      expect(find.text(he.lecturePrepPreparingBody), findsOneWidget);
      expect(find.text(he.lecturePrepMaterialsHeader), findsOneWidget);
      expect(find.text('מצגת הרצאה 4'), findsOneWidget);
      for (final heading in partHeadings) {
        expect(find.text(heading), findsNothing);
      }
      expect(find.byType(SummaryRating), findsNothing);
      expect(find.text(he.lecturePrepSampleLabel), findsOneWidget);
    });

    testWidgets('no materials: never any summary text, even if some arrived', (
      tester,
    ) async {
      // Defensive: even a noMaterials summary that carries text shows none.
      const leaked = LectureSummary(
        id: 'summary-os-5',
        lectureId: os5,
        status: SummaryStatus.noMaterials,
        origin: SummaryOrigin.sample,
        previous: 'טקסט שלא אמור להופיע',
        today: 'גם זה לא',
        link: 'וגם לא זה',
      );
      await pumpPrep(tester, os5, stubFor(os5, summary: leaked));
      expect(find.text(he.lecturePrepNoMaterialsTitle), findsOneWidget);
      expect(find.text(he.lecturePrepNoMaterialsBody), findsOneWidget);
      expect(find.text('טקסט שלא אמור להופיע'), findsNothing);
      expect(find.text('גם זה לא'), findsNothing);
      expect(find.text('וגם לא זה'), findsNothing);
      for (final heading in partHeadings) {
        expect(find.text(heading), findsNothing);
      }
      expect(find.byType(SummaryRating), findsNothing);
      expect(find.text(he.lecturePrepSampleLabel), findsNothing);
      expect(find.byType(AiGeneratedLabel), findsNothing);
      expect(find.text(he.lecturePrepMaterialsHeader), findsNothing);
    });

    testWidgets('no materials on the demo data', (tester) async {
      await pumpPrep(tester, os5, fakeLectures());
      expect(find.text(he.lecturePrepNoMaterialsTitle), findsOneWidget);
      expect(find.byType(SummaryParts), findsNothing);
    });

    testWidgets('unavailable: message and original materials, no rating', (
      tester,
    ) async {
      await pumpPrep(tester, os3, fakeLectures());
      expect(find.text(he.lecturePrepUnavailableTitle), findsOneWidget);
      expect(find.text(he.lecturePrepUnavailableBody), findsOneWidget);
      expect(find.text('מצגת הרצאה 3'), findsOneWidget);
      expect(find.byType(SummaryRating), findsNothing);
      for (final heading in partHeadings) {
        expect(find.text(heading), findsNothing);
      }
    });

    testWidgets('partial: label and explanation, parts and rating', (
      tester,
    ) async {
      await pumpPrep(tester, ds5, fakeLectures());
      expect(find.text(he.lecturePrepPartialLabel), findsOneWidget);
      expect(find.text(he.lecturePrepPartialHelp), findsOneWidget);
      for (final heading in partHeadings) {
        expect(find.text(heading), findsOneWidget);
      }
      expect(find.byType(SummaryRating), findsOneWidget);
    });

    testWidgets('partial: a missing part is left out, with no empty heading', (
      tester,
    ) async {
      final ds = summaryOf(ds5);
      final noLink = LectureSummary(
        id: ds.id,
        lectureId: ds.lectureId,
        status: SummaryStatus.partial,
        origin: SummaryOrigin.sample,
        previous: ds.previous,
        today: ds.today,
      );
      await pumpPrep(tester, ds5, stubFor(ds5, summary: noLink));
      expect(find.text(he.lecturePrepPrevious), findsOneWidget);
      expect(find.text(he.lecturePrepTodayPart), findsOneWidget);
      expect(find.text(he.lecturePrepLink), findsNothing);
    });

    testWidgets('a lecture that is missing or not mine: "not found", no data', (
      tester,
    ) async {
      await pumpPrep(tester, 'lecture-of-someone-else', fakeLectures());
      expect(find.text(he.lecturePrepNotFoundTitle), findsOneWidget);
      expect(find.byType(LectureHeader), findsNothing);
      expect(find.byType(SummaryRating), findsNothing);
      expect(find.text(he.retryAction), findsNothing);
    });

    testWidgets('a load error offers "try again", which reloads', (
      tester,
    ) async {
      final repo = StubLectures(
        lectures: [
          const Failed(DomainError(DomainErrorKind.network)),
          Ready(lecture(ds6), sync: sync),
        ],
        summary: Ready(summaryOf(ds6), sync: sync),
      );
      await pumpPrep(tester, ds6, repo);
      expect(find.text(he.errorTitle), findsOneWidget);
      expect(find.byType(LectureHeader), findsNothing);

      await tester.tap(find.text(he.retryAction));
      await tester.pumpAndSettle();
      expect(repo.lectureWatches, 2);
      expect(find.byType(LectureHeader), findsOneWidget);
      expect(find.text(he.lecturePrepPrevious), findsOneWidget);
    });
  });

  group('accessibility (NFR-8)', () {
    for (final id in [ds6, os4, os5, os3, ds5]) {
      testWidgets('$id: tap targets, labels and contrast', (tester) async {
        final semantics = tester.ensureSemantics();
        await pumpPrep(tester, id, fakeLectures());
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantics.dispose();
      });
    }

    testWidgets('rating buttons are at least 48×48', (tester) async {
      await pumpPrep(tester, ds6, fakeLectures());
      for (final rating in Rating.values) {
        final size = tester.getSize(rateButton(rating));
        expect(size.width, greaterThanOrEqualTo(48));
        expect(size.height, greaterThanOrEqualTo(48));
      }
    });

    testWidgets('part headings are headers for screen readers', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpPrep(tester, ds6, fakeLectures());
      for (final heading in partHeadings) {
        final node = tester.getSemantics(find.text(heading));
        expect(node.flagsCollection.isHeader, isTrue);
      }
      semantics.dispose();
    });

    for (final id in [ds6, os4]) {
      testWidgets('$id: 200% text, no overflow', (tester) async {
        useTextScale(tester, 2);
        await pumpPrep(tester, id, fakeLectures());
        expect(tester.takeException(), isNull);
        await tester.scrollUntilVisible(lectureModeButton, 300);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
