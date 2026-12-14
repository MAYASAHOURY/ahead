import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/data/app_dependencies.dart';
import 'package:ahead/data/fake/fake.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/assignments/assignments_screen.dart';
import 'package:ahead/features/my_day/my_day_screen.dart';
import 'package:ahead/features/my_day/my_day_sections.dart';

import '../../helpers/pump_he.dart';

final AppLocalizations he = lookupAppLocalizations(const Locale('he'));

/// Monday 14.12.2026, 08:30. Noa's assignments: "מטלה 2" 17.12 (moved from
/// 14.12), "דוח מעבדה" 20.12, "פרויקט סופי" 24.12.
final DateTime kNow = DateTime(2026, 12, 14, 8, 30);
DateTime clock() => kNow;
final NoaScenario noa = NoaScenario(kNow);

AppDependencies demo() =>
    AppDependencies.demo(clock: clock, latency: Duration.zero);

Future<void> pumpAssignments(
  WidgetTester tester,
  AssignmentsRepository repo,
) async {
  usePhoneView(tester);
  await pumpScreenHe(tester, AssignmentsScreen(repository: repo, clock: clock));
  await tester.pumpAndSettle();
}

AssignmentItem item(
  Assignment a, {
  bool submitted = false,
  DateTime? previousDueAt,
}) => AssignmentItem(
  assignment: a,
  courseName: NoaScenario.courseName(a.courseId),
  submitted: submitted,
  previousDueAt: previousDueAt,
);

/// An assignment whose deadline was 3 days ago.
final Assignment pastDue = Assignment(
  id: 'past-due',
  courseId: noa.assignment2.courseId,
  title: 'תרגיל 1',
  dueAt: DateTime(2026, 12, 11, 23, 59),
);

/// Shows fixed snapshots (one per watch call, the last one repeats) and
/// answers `setSubmitted` with [saveResult], or waits for [gate].
class StubAssignments implements AssignmentsRepository {
  StubAssignments(this.snapshots, {this.saveResult = const Ok(null)});

  final List<Snapshot<List<AssignmentItem>>> snapshots;
  final Result<void> saveResult;
  Completer<void>? gate;
  var watches = 0;
  final saves = <(String, bool)>[];

  @override
  Stream<Snapshot<List<AssignmentItem>>> watchAssignments() {
    final i = watches < snapshots.length ? watches : snapshots.length - 1;
    watches++;
    return Stream.value(snapshots[i]);
  }

  @override
  Future<Result<void>> setSubmitted(
    String assignmentId, {
    required bool submitted,
  }) async {
    saves.add((assignmentId, submitted));
    await gate?.future;
    return saveResult;
  }
}

Ready<List<AssignmentItem>> ready(List<AssignmentItem> items) =>
    Ready(items, sync: SyncInfo(lastUpdated: kNow));

Finder row(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(AssignmentRow));

Finder checkboxOf(String title) =>
    find.descendant(of: row(title), matching: find.byType(Checkbox));

bool isChecked(WidgetTester tester, String title) =>
    tester.widget<Checkbox>(checkboxOf(title)).value ?? false;

void main() {
  group('All assignments by deadline (US-D2-1, FR-12), Hebrew RTL', () {
    testWidgets('loading: a spinner with "טוען…"', (tester) async {
      usePhoneView(tester);
      await pumpScreenHe(
        tester,
        AssignmentsScreen(
          repository: StubAssignments([const Loading()]),
          clock: clock,
        ),
      );
      expect(find.byType(AheadLoadingState), findsOneWidget);
      expect(find.bySemanticsLabel(he.loadingLabel), findsOneWidget);
    });

    testWidgets('normal: every course, earliest first, course + time left', (
      tester,
    ) async {
      await pumpAssignments(tester, demo().assignments);
      final titles = ['מטלה 2', 'דוח מעבדה', 'פרויקט סופי'];
      final ys = [for (final t in titles) tester.getTopLeft(row(t)).dy];
      expect(ys, orderedEquals([...ys]..sort()));

      expect(
        find.descendant(
          of: row('מטלה 2'),
          matching: find.text(he.assignmentsDaysLeft(3)),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: row('מטלה 2'),
          matching: find.textContaining('מבני נתונים'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: row('דוח מעבדה'),
          matching: find.textContaining('מערכות הפעלה'),
        ),
        findsOneWidget,
      );
      // ahead never submits to Moodle: the screen says so.
      expect(find.text(he.assignmentsPersonalNote), findsOneWidget);
    });

    testWidgets('edge: past due and not submitted → "המועד עבר" + icon', (
      tester,
    ) async {
      await pumpAssignments(
        tester,
        StubAssignments([
          ready([item(pastDue), item(noa.assignment2)]),
        ]),
      );
      expect(
        find.descendant(
          of: row('תרגיל 1'),
          matching: find.text(he.assignmentsOverdue),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: row('תרגיל 1'),
          matching: find.byIcon(Icons.warning_amber_rounded),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: row('מטלה 2'),
          matching: find.text(he.assignmentsOverdue),
        ),
        findsNothing,
      );
    });

    testWidgets('edge: past due but submitted → "הוגשה", not overdue', (
      tester,
    ) async {
      await pumpAssignments(
        tester,
        StubAssignments([
          ready([item(pastDue, submitted: true)]),
        ]),
      );
      expect(find.text(he.assignmentsSubmitted), findsOneWidget);
      expect(find.text(he.assignmentsOverdue), findsNothing);
    });

    testWidgets('edge: no assignments → "אין מטלות כרגע"', (tester) async {
      await pumpAssignments(
        tester,
        StubAssignments([Empty(sync: SyncInfo(lastUpdated: kNow))]),
      );
      expect(find.text(he.assignmentsEmpty), findsOneWidget);
      expect(find.byType(AssignmentRow), findsNothing);
    });

    testWidgets('error: "משהו השתבש" + "לנסות שוב" loads again', (
      tester,
    ) async {
      final repo = StubAssignments([
        const Failed(DomainError(DomainErrorKind.network)),
        ready([item(noa.assignment2)]),
      ]);
      await pumpAssignments(tester, repo);
      expect(find.text(he.errorTitle), findsOneWidget);

      await tester.tap(find.text(he.retryAction));
      await tester.pumpAndSettle();
      expect(repo.watches, 2);
      expect(find.byType(AssignmentRow), findsOneWidget);
    });
  });

  group('Mark submitted and undo (US-D2-2, FR-13), Hebrew RTL', () {
    // Maya's review on #40: with an action, the SnackBar used to stay open.
    testWidgets('the "ביטול" SnackBar goes away by itself', (tester) async {
      final deps = demo();
      await pumpAssignments(tester, deps.assignments);
      await tester.tap(checkboxOf('מטלה 2'));
      await tester.pumpAndSettle();
      expect(find.text(he.assignmentsUndo), findsOneWidget);

      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
      expect(find.text(he.assignmentsUndo), findsNothing);
      expect(isChecked(tester, 'מטלה 2'), isTrue);
    });

    testWidgets('mark → "הוגשה", stays in the list, SnackBar with "ביטול"', (
      tester,
    ) async {
      final deps = demo();
      await pumpAssignments(tester, deps.assignments);

      await tester.tap(checkboxOf('מטלה 2'));
      await tester.pumpAndSettle();

      expect(isChecked(tester, 'מטלה 2'), isTrue);
      expect(
        find.descendant(
          of: row('מטלה 2'),
          matching: find.text(he.assignmentsSubmitted),
        ),
        findsOneWidget,
      );
      expect(find.byType(AssignmentRow), findsNWidgets(3));
      expect(
        find.text(he.assignmentsMarkedSubmitted('מטלה 2')),
        findsOneWidget,
      );
      expect(find.text(he.assignmentsUndo), findsOneWidget);
      expect(
        (deps.assignments as FakeAssignmentsRepository).isSubmitted(
          noa.assignment2.id,
        ),
        isTrue,
      );
    });

    testWidgets('"ביטול" in the SnackBar restores the previous state', (
      tester,
    ) async {
      final deps = demo();
      final fake = deps.assignments as FakeAssignmentsRepository;
      await pumpAssignments(tester, deps.assignments);

      await tester.tap(checkboxOf('מטלה 2'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(he.assignmentsUndo));
      await tester.pumpAndSettle();

      expect(fake.isSubmitted(noa.assignment2.id), isFalse);
      expect(isChecked(tester, 'מטלה 2'), isFalse);
      expect(
        find.descendant(
          of: row('מטלה 2'),
          matching: find.text(he.assignmentsDaysLeft(3)),
        ),
        findsOneWidget,
      );
      // An undo doesn't offer another undo.
      expect(find.text(he.assignmentsUndo), findsNothing);
    });

    testWidgets('unmark → "הסימון בוטל" with "ביטול"', (tester) async {
      final deps = demo();
      // A fake-timer future: run it on the real event loop, not fake time.
      await tester.runAsync(
        () => deps.assignments.setSubmitted(noa.labReport.id, submitted: true),
      );
      await pumpAssignments(tester, deps.assignments);
      expect(isChecked(tester, 'דוח מעבדה'), isTrue);

      await tester.tap(checkboxOf('דוח מעבדה'));
      await tester.pumpAndSettle();
      expect(isChecked(tester, 'דוח מעבדה'), isFalse);
      expect(find.text(he.assignmentsUnmarked('דוח מעבדה')), findsOneWidget);
      expect(find.text(he.assignmentsUndo), findsOneWidget);
    });

    testWidgets('double tap while saving sends one request', (tester) async {
      final repo = StubAssignments([
        ready([item(noa.assignment2)]),
      ])..gate = Completer<void>();
      await pumpAssignments(tester, repo);

      await tester.tap(checkboxOf('מטלה 2'));
      await tester.pump();
      expect(tester.widget<Checkbox>(checkboxOf('מטלה 2')).onChanged, isNull);
      await tester.tap(checkboxOf('מטלה 2'), warnIfMissed: false);
      await tester.pump();
      expect(repo.saves, [(noa.assignment2.id, true)]);

      repo.gate!.complete();
      await tester.pumpAndSettle();
      expect(repo.saves, hasLength(1));
    });

    testWidgets('save fails → checkbox goes back, "לא הצלחנו לשמור"', (
      tester,
    ) async {
      final repo = StubAssignments([
        ready([item(noa.assignment2)]),
      ], saveResult: const Err(DomainError(DomainErrorKind.network)));
      await pumpAssignments(tester, repo);

      await tester.tap(checkboxOf('מטלה 2'));
      await tester.pumpAndSettle();
      expect(isChecked(tester, 'מטלה 2'), isFalse);
      expect(find.text(he.assignmentsSaveFailed), findsOneWidget);
      expect(find.text(he.assignmentsUndo), findsNothing);
    });

    testWidgets('marked here → "הוגשה" on My Day too (shared demo store)', (
      tester,
    ) async {
      final deps = demo();
      await pumpAssignments(tester, deps.assignments);
      await tester.tap(checkboxOf('מטלה 2'));
      await tester.pumpAndSettle();

      await pumpScreenHe(
        tester,
        MyDayScreen(
          repository: deps.myDay,
          onOpenSummary: (_) {},
          onOpenAssignments: () {},
          onOpenNotifications: () {},
        ),
      );
      await tester.pumpAndSettle();
      final myDayRow = find.ancestor(
        of: find.text('מטלה 2'),
        matching: find.byType(AssignmentTile),
      );
      await tester.scrollUntilVisible(
        myDayRow,
        100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.descendant(
          of: myDayRow,
          matching: find.textContaining(he.myDaySubmitted),
        ),
        findsOneWidget,
      );
    });
  });

  testWidgets('moved deadline: "מועד ההגשה השתנה: 14.12 ← 17.12" (US-D2-3)', (
    tester,
  ) async {
    await pumpAssignments(tester, demo().assignments);
    expect(
      find.descendant(
        of: row('מטלה 2'),
        matching: find.text(
          he.deadlineChangedTag(ltrIsolate('14.12'), ltrIsolate('17.12')),
        ),
      ),
      findsOneWidget,
    );
    expect(find.byType(AheadDeadlineChangedTag), findsOneWidget);
  });

  group('Accessibility (NFR-8)', () {
    testWidgets('tap targets, labels and contrast, incl. overdue', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpAssignments(
        tester,
        StubAssignments([
          ready([
            item(pastDue),
            item(noa.assignment2, previousDueAt: noa.assignment2PreviousDueAt),
            item(noa.labReport, submitted: true),
          ]),
        ]),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      semantics.dispose();
    });

    testWidgets('each checkbox is announced with its assignment name', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpAssignments(tester, demo().assignments);
      final node = tester.getSemantics(checkboxOf('מטלה 2'));
      expect(node.getSemanticsData().label, contains('מטלה 2'));
      expect(tester.widget<Checkbox>(checkboxOf('מטלה 2')).value, isFalse);
      expect(
        node.getSemanticsData().flagsCollection.isChecked.name,
        isNot('none'),
      );
      semantics.dispose();
    });

    testWidgets('200% text: no overflow', (tester) async {
      useTextScale(tester, 2);
      await pumpAssignments(tester, demo().assignments);
      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(
        find.text('פרויקט סופי'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
    });
  });
}
