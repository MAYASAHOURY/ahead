import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/data/app_dependencies.dart';
import 'package:ahead/data/fake/fake.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/my_day/my_day_format.dart';
import 'package:ahead/features/my_day/my_day_screen.dart';
import 'package:ahead/features/my_day/my_day_sections.dart';

import '../../helpers/pump_he.dart';

final AppLocalizations he = lookupAppLocalizations(const Locale('he'));

/// Monday 14.12.2026, 08:30: Noa has "מבני נתונים" at 10:00 and "מערכות
/// הפעלה" at 14:00; "מטלה 2" is due 17.12 (moved from 14.12); the demo's
/// last sync was 75 minutes ago (07:15).
final DateTime kNow = DateTime(2026, 12, 14, 8, 30);
DateTime clock() => kNow;
final NoaScenario noa = NoaScenario(kNow);

FakeMyDayRepository fakeMyDay({
  FakeMyDayMode mode = FakeMyDayMode.normal,
  bool notificationsEnabled = true,
}) => FakeMyDayRepository(
  mode: mode,
  clock: clock,
  notificationsEnabled: notificationsEnabled,
);

/// Records the screen's navigation callbacks.
class Taps {
  final summaries = <Lecture>[];
  var assignments = 0;
  var notifications = 0;
}

Future<Taps> pumpMyDay(WidgetTester tester, MyDayRepository repo) async {
  usePhoneView(tester);
  final taps = Taps();
  await pumpScreenHe(
    tester,
    MyDayScreen(
      repository: repo,
      onOpenSummary: taps.summaries.add,
      onOpenAssignments: () => taps.assignments++,
      onOpenNotifications: () => taps.notifications++,
    ),
  );
  await tester.pumpAndSettle();
  return taps;
}

/// A repository that shows one fixed [MyDay] (states the Noa fake has no
/// mode for) and counts refreshes.
class StubMyDay implements MyDayRepository {
  StubMyDay(this.snapshot, {this.refreshResult = const Ok(null)});

  final Snapshot<MyDay> snapshot;
  final Result<void> refreshResult;
  var refreshes = 0;

  @override
  Stream<Snapshot<MyDay>> watchMyDay() => Stream.value(snapshot);

  @override
  Future<Result<void>> refresh() async {
    refreshes++;
    return refreshResult;
  }
}

AssignmentItem item(Assignment a, {bool submitted = false}) => AssignmentItem(
  assignment: a,
  courseName: NoaScenario.courseName(a.courseId),
  submitted: submitted,
);

MyDay dayWithoutLectures({
  List<AssignmentItem> upcoming = const [],
  AssignmentItem? next,
}) => MyDay(
  date: DateTime(kNow.year, kNow.month, kNow.day),
  todayLectures: const [],
  upcomingAssignments: upcoming,
  nextAssignment: next,
  newNotifications: const [],
);

Ready<MyDay> ready(MyDay day) => Ready(day, sync: SyncInfo(lastUpdated: kNow));

String nextAssignmentText(Assignment a) =>
    '${he.myDayNoLecturesToday}. ${he.myDayNextAssignment(a.title, NoaScenario.courseName(a.courseId), formatDueDate(a.dueAt))}';

/// The tile of the assignment titled [title].
Finder assignmentTile(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(AssignmentTile));

Future<void> pullToRefresh(WidgetTester tester) async {
  await tester.fling(find.byType(ListView), const Offset(0, 400), 1000);
  await tester.pumpAndSettle();
}

void main() {
  group('MyDayScreen (FR-4, US-2, PRD D1), Hebrew RTL', () {
    testWidgets('loading: a spinner with "טוען…" for screen readers', (
      tester,
    ) async {
      usePhoneView(tester);
      await pumpScreenHe(
        tester,
        MyDayScreen(
          repository: StubMyDay(const Loading()),
          onOpenSummary: (_) {},
          onOpenAssignments: () {},
          onOpenNotifications: () {},
        ),
      );
      expect(find.byType(AheadLoadingState), findsOneWidget);
      expect(find.bySemanticsLabel(he.loadingLabel), findsOneWidget);
    });

    testWidgets('normal: next lecture, today by time, this week by deadline', (
      tester,
    ) async {
      await pumpMyDay(tester, fakeMyDay());

      // Next lecture card: 10:00 hasn't started yet.
      final card = find.byType(NextLectureCard);
      expect(card, findsOneWidget);
      expect(
        find.descendant(of: card, matching: find.text('מבני נתונים')),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: card,
          matching: find.text(he.myDayLectureLine(6, 'רקורסיה')),
        ),
        findsOneWidget,
      );

      // Today's lectures in time order.
      final today = find.byType(TodayLectureTile);
      expect(today, findsNWidgets(2));
      final first = tester.getTopLeft(today.at(0)).dy;
      final second = tester.getTopLeft(today.at(1)).dy;
      expect(first, lessThan(second));
      expect(find.text('${ltrIsolate('10:00')} · מבני נתונים'), findsOneWidget);
      expect(
        find.text('${ltrIsolate('14:00')} · מערכות הפעלה'),
        findsOneWidget,
      );

      // Due this week: מטלה 2 (in 3 days) and דוח מעבדה, not the project
      // that is 10 days away.
      await tester.scrollUntilVisible(
        find.text('דוח מעבדה'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('מטלה 2'), findsOneWidget);
      expect(find.text('פרויקט סופי'), findsNothing);
      expect(
        find.descendant(
          of: assignmentTile('מטלה 2'),
          matching: find.textContaining(he.myDayDaysLeft(3)),
        ),
        findsOneWidget,
      );
    });

    testWidgets('normal: moved deadline shows "12.12 ← 15.12" style tag', (
      tester,
    ) async {
      await pumpMyDay(tester, fakeMyDay());
      final tag = he.deadlineChangedTag(
        ltrIsolate('14.12'),
        ltrIsolate('17.12'),
      );
      await tester.scrollUntilVisible(
        find.text(tag),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.descendant(of: assignmentTile('מטלה 2'), matching: find.text(tag)),
        findsOneWidget,
      );
      expect(find.byType(AheadDeadlineChangedTag), findsOneWidget);
    });

    testWidgets('normal: the bell shows the unread count and says it', (
      tester,
    ) async {
      final taps = await pumpMyDay(tester, fakeMyDay());
      final unread = noa.notifications.where((n) => !n.read).length;
      expect(unread, greaterThan(0));
      expect(find.byTooltip(he.myDayNotifications(unread)), findsOneWidget);
      expect(find.text('$unread'), findsOneWidget);

      await tester.tap(find.byTooltip(he.myDayNotifications(unread)));
      expect(taps.notifications, 1);
    });

    testWidgets('normal: the card is one sentence and opens the summary', (
      tester,
    ) async {
      final taps = await pumpMyDay(tester, fakeMyDay());
      final label = tester
          .getSemantics(find.byType(NextLectureCard))
          .getSemanticsData()
          .label;
      for (final part in [
        he.myDayNextLectureHeader,
        'מבני נתונים',
        he.myDayLectureLine(6, 'רקורסיה'),
        'חדר 204',
        he.myDaySummaryReady,
        he.myDayOpenSummary,
      ]) {
        expect(label, contains(part));
      }

      await tester.tap(find.byType(NextLectureCard));
      expect(taps.summaries.single.id, noa.dsLecture6.id);
    });

    testWidgets('"לכל המטלות" and an assignment row open D2 in one tap', (
      tester,
    ) async {
      final taps = await pumpMyDay(tester, fakeMyDay());
      await tester.tap(find.text(he.myDayAllAssignments));
      expect(taps.assignments, 1);

      await tester.scrollUntilVisible(
        find.text('מטלה 2'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('מטלה 2'));
      expect(taps.assignments, 2);
    });

    testWidgets('marked submitted in D2 → stays in the list as "הוגשה"', (
      tester,
    ) async {
      final deps = AppDependencies.demo(clock: clock, latency: Duration.zero);
      await pumpMyDay(tester, deps.myDay);

      final marking = deps.assignments.setSubmitted(
        noa.assignment2.id,
        submitted: true,
      );
      await tester.pumpAndSettle();
      expect(await marking, isA<Ok<void>>());

      await tester.scrollUntilVisible(
        find.text('מטלה 2'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.descendant(
          of: assignmentTile('מטלה 2'),
          matching: find.textContaining(he.myDaySubmitted),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: assignmentTile('דוח מעבדה'),
          matching: find.textContaining(he.myDaySubmitted),
        ),
        findsNothing,
      );
    });
  });

  group('Day without lectures (US-D1-2), Hebrew RTL', () {
    testWidgets('lectures none, assignments this week: message + list', (
      tester,
    ) async {
      await pumpMyDay(
        tester,
        StubMyDay(
          ready(
            dayWithoutLectures(
              upcoming: [item(noa.assignment2), item(noa.labReport)],
              next: item(noa.assignment2),
            ),
          ),
        ),
      );
      expect(find.text(nextAssignmentText(noa.assignment2)), findsOneWidget);
      expect(find.byType(NextLectureCard), findsNothing);
      expect(find.byType(TodayLectureTile), findsNothing);
      expect(find.byType(AssignmentTile), findsNWidgets(2));
    });

    testWidgets('nothing this week: next assignment even 10 days away', (
      tester,
    ) async {
      // The Noa fake's empty day: no lectures, nothing due within 7 days.
      await pumpMyDay(tester, fakeMyDay(mode: FakeMyDayMode.emptyDay));
      expect(find.text(nextAssignmentText(noa.finalProject)), findsOneWidget);
      expect(find.text(he.myDayNothingDueThisWeek), findsOneWidget);
      expect(find.byType(AheadEmptyState), findsNothing);
    });

    testWidgets('all submitted or none: only "אין היום הרצאות"', (
      tester,
    ) async {
      await pumpMyDay(
        tester,
        StubMyDay(
          ready(
            dayWithoutLectures(
              upcoming: [item(noa.assignment2, submitted: true)],
            ),
          ),
        ),
      );
      expect(find.text(he.myDayNoLecturesToday), findsOneWidget);
      expect(find.textContaining('המטלה הבאה'), findsNothing);
    });

    testWidgets('nearest marked submitted: "המטלה הבאה" is the next one', (
      tester,
    ) async {
      await pumpMyDay(
        tester,
        StubMyDay(
          ready(
            dayWithoutLectures(
              upcoming: [
                item(noa.assignment2, submitted: true),
                item(noa.labReport),
              ],
              next: item(noa.labReport),
            ),
          ),
        ),
      );
      expect(find.text(nextAssignmentText(noa.labReport)), findsOneWidget);
      expect(find.textContaining('המטלה הבאה: מטלה 2'), findsNothing);
    });
  });

  group('Offline, failure, refresh (US-D1-3/4, NFR-13), Hebrew RTL', () {
    testWidgets('offline: cached data + "אין חיבור · עודכן לאחרונה 07:15"', (
      tester,
    ) async {
      await pumpMyDay(tester, fakeMyDay(mode: FakeMyDayMode.offline));
      expect(find.byType(AheadOfflineBanner), findsOneWidget);
      expect(
        find.text(he.offlineLastUpdated(ltrIsolate('07:15'))),
        findsOneWidget,
      );
      expect(find.byType(NextLectureCard), findsOneWidget);
    });

    testWidgets('failure: error with "לנסות שוב", which loads again', (
      tester,
    ) async {
      final repo = fakeMyDay(mode: FakeMyDayMode.failure);
      await pumpMyDay(tester, repo);
      expect(find.text(he.errorTitle), findsOneWidget);
      expect(find.byType(NextLectureCard), findsNothing);

      repo.setMode(FakeMyDayMode.normal);
      await tester.tap(find.text(he.retryAction));
      await tester.pumpAndSettle();
      expect(find.text(he.errorTitle), findsNothing);
      expect(find.byType(NextLectureCard), findsOneWidget);
    });

    testWidgets('pull to refresh with a connection: refreshes, no error', (
      tester,
    ) async {
      final repo = StubMyDay(ready(dayWithoutLectures()));
      await pumpMyDay(tester, repo);
      await pullToRefresh(tester);
      expect(repo.refreshes, 1);
      expect(find.text(he.myDayRefreshFailed), findsNothing);
    });

    testWidgets('pull to refresh offline: data stays, bar + message', (
      tester,
    ) async {
      await pumpMyDay(tester, fakeMyDay(mode: FakeMyDayMode.offline));
      await pullToRefresh(tester);
      expect(find.text(he.myDayRefreshFailed), findsOneWidget);
      expect(find.byType(AheadOfflineBanner), findsOneWidget);
      expect(find.byType(NextLectureCard), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('notifications off: "התראות כבויות" banner (US-6)', (
      tester,
    ) async {
      await pumpMyDay(tester, fakeMyDay(notificationsEnabled: false));
      expect(find.byType(NotificationsOffBanner), findsOneWidget);
      expect(find.text(he.myDayNotificationsOffTitle), findsOneWidget);

      await pumpMyDay(tester, fakeMyDay());
      expect(find.byType(NotificationsOffBanner), findsNothing);
    });
  });

  group('Accessibility (NFR-8)', () {
    for (final mode in FakeMyDayMode.values) {
      testWidgets('tap targets, labels and contrast: ${mode.name}', (
        tester,
      ) async {
        final semantics = tester.ensureSemantics();
        await pumpMyDay(
          tester,
          fakeMyDay(mode: mode, notificationsEnabled: false),
        );
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        semantics.dispose();
      });
    }

    testWidgets('200% text: no overflow, everything reachable', (tester) async {
      useTextScale(tester, 2);
      await pumpMyDay(tester, fakeMyDay(notificationsEnabled: false));
      expect(tester.takeException(), isNull);
      await tester.scrollUntilVisible(
        find.text('דוח מעבדה'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('Lecture-mode entry (S-8, FR-8, NFR-12), Hebrew RTL', () {
    final live = LiveLecture(
      lecture: noa.dsLecture6,
      courseName: 'מבני נתונים',
      slideCount: 30,
    );
    const entryKey = ValueKey('my-day.open-lecture-mode');

    Future<List<String>> pumpWithLive(
      WidgetTester tester,
      Snapshot<LiveLecture> snapshot,
    ) async {
      usePhoneView(tester);
      final opened = <String>[];
      await pumpScreenHe(
        tester,
        MyDayScreen(
          repository: fakeMyDay(),
          onOpenSummary: (_) {},
          onOpenAssignments: () {},
          onOpenNotifications: () {},
          lectureMode: _LiveOnly(snapshot),
          onOpenLectureMode: () => opened.add('lecture-mode'),
        ),
      );
      await tester.pumpAndSettle();
      return opened;
    }

    testWidgets('a live lecture: the entry comes first; 1 tap opens it', (
      tester,
    ) async {
      final opened = await pumpWithLive(
        tester,
        Ready(live, sync: SyncInfo(lastUpdated: kNow)),
      );
      expect(find.byKey(entryKey), findsOneWidget);
      expect(find.text(he.myDayLectureModeTitle), findsOneWidget);
      expect(
        find.text(he.myDayLectureModeNow('מבני נתונים', 6)),
        findsOneWidget,
      );
      // Above the next lecture.
      expect(
        tester.getTopLeft(find.byKey(entryKey)).dy,
        lessThan(tester.getTopLeft(find.byType(NextLectureCard)).dy),
      );
      await tester.tap(find.byKey(entryKey));
      expect(opened, ['lecture-mode']);
    });

    for (final snapshot in <Snapshot<LiveLecture>>[
      Empty(sync: SyncInfo(lastUpdated: kNow)),
      const Loading(),
      const Failed(DomainError(DomainErrorKind.network)),
    ]) {
      testWidgets('no entry while there is no live lecture: $snapshot', (
        tester,
      ) async {
        await pumpWithLive(tester, snapshot);
        expect(find.byKey(entryKey), findsNothing);
        expect(find.byType(NextLectureCard), findsOneWidget);
      });
    }

    testWidgets('the entry meets the NFR-8 guidelines, also at 200% text', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpWithLive(
        tester,
        Ready(live, sync: SyncInfo(lastUpdated: kNow)),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      useTextScale(tester, 2);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      semantics.dispose();
    });
  });

  test('dates and times: dd.MM, 24-hour, isolated LTR', () {
    expect(formatShortDate(DateTime(2027, 1, 5)), '05.01');
    expect(formatTime24(DateTime(2026, 12, 14, 9, 5)), '09:05');
    expect(
      formatDueDate(DateTime(2026, 12, 17, 23, 59)),
      '${ltrIsolate('17.12')}, ${ltrIsolate('23:59')}',
    );
    expect(calendarDaysBetween(kNow, DateTime(2026, 12, 17, 23, 59)), 3);
    expect(
      formatWhen(he, kNow, DateTime(2026, 12, 15, 10)),
      he.myDayWhen(he.myDayTomorrow, ltrIsolate('10:00')),
    );
  });

  test('every myDay key exists in Hebrew and English', () {
    final en = lookupAppLocalizations(const Locale('en'));
    expect(en.myDayNoLecturesToday, isNot(he.myDayNoLecturesToday));
    expect(he.myDaySubmitted, 'הוגשה');
    expect(he.myDayNoLecturesToday, 'אין היום הרצאות');
  });
}

/// Only the live lecture, for My Day's lecture-mode entry; the rest of
/// lecture mode is tested in test/features/lecture_mode.
class _LiveOnly implements LectureModeRepository {
  _LiveOnly(this.snapshot);

  final Snapshot<LiveLecture> snapshot;

  @override
  Stream<Snapshot<LiveLecture>> watchLiveLecture() => Stream.value(snapshot);

  @override
  Stream<Snapshot<List<TrackedMark>>> watchMarks(String lectureId) =>
      const Stream.empty();

  @override
  Future<Result<MarkReceipt>> markConfusion({
    required String lectureId,
    required int slide,
  }) async => const Err(DomainError(DomainErrorKind.notFound));

  @override
  Future<Result<void>> undoMark(String markId) async =>
      const Err(DomainError(DomainErrorKind.notFound));
}
