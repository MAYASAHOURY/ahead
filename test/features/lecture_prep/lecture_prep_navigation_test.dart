import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:ahead/app/app.dart';
import 'package:ahead/app/routes.dart';
import 'package:ahead/data/app_dependencies.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/lecture_mode/lecture_mode_screen.dart';
import 'package:ahead/features/lecture_prep/lecture_prep_screen.dart';
import 'package:ahead/features/my_day/my_day_screen.dart';
import 'package:ahead/features/my_day/my_day_sections.dart';

import '../../helpers/pump_he.dart';
import '../my_day/my_day_navigation_test.dart' show signedInDemo, tab, title;
import 'lecture_prep_screen_test.dart' show he;

Future<void> pumpApp(
  WidgetTester tester, {
  AppDependencies? dependencies,
  String initialLocation = AppRoutes.myDay,
}) async {
  usePhoneView(tester);
  await tester.pumpWidget(
    AheadApp(
      dependencies: dependencies ?? signedInDemo(),
      initialLocation: initialLocation,
    ),
  );
  await tester.pumpAndSettle();
}

LecturePrepScreen shownPrep(WidgetTester tester) =>
    tester.widget<LecturePrepScreen>(find.byType(LecturePrepScreen));

/// S-7 is full screen above the tab shell (PRD D3 §7): opened with push from
/// any tab, and "back" returns to where it was opened.
void main() {
  testWidgets('1 tap: next-lecture card → its summary, above the shell', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byType(NextLectureCard));
    await tester.pumpAndSettle();

    expect(shownPrep(tester).lectureId, 'lecture-ds-6');
    expect(title(he.screenSummary), findsOneWidget);
    expect(find.text(he.lecturePrepPrevious), findsOneWidget);
    // Full screen over the shell: no bottom navigation bar.
    expect(find.byType(NavigationBar), findsNothing);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(LecturePrepScreen), findsNothing);
    expect(find.byType(MyDayScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  testWidgets('"מצב הרצאה" on the summary opens S-8; back → My Day', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byType(NextLectureCard));
    await tester.pumpAndSettle();
    expect(shownPrep(tester).lectureId, 'lecture-ds-6');

    final button = find.widgetWithText(
      OutlinedButton,
      he.lecturePrepLectureMode,
    );
    await tester.scrollUntilVisible(button, 200);
    await tester.tap(button);
    await tester.pumpAndSettle();

    expect(find.byType(LecturePrepScreen), findsNothing);
    expect(find.byType(LectureModeScreen), findsOneWidget);
    expect(title(he.screenLectureMode), findsOneWidget);
    expect(
      find.byKey(const ValueKey('lecture-mode.mark-button')),
      findsOneWidget,
    );

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(LectureModeScreen), findsNothing);
    expect(find.byType(MyDayScreen), findsOneWidget);
  });

  testWidgets('1 tap: a "today" row opens that lecture (preparing)', (
    tester,
  ) async {
    await pumpApp(tester);
    final row = find.byWidgetPredicate(
      (w) => w is TodayLectureTile && w.card.lecture.id == 'lecture-os-4',
    );
    await tester.scrollUntilVisible(row, 200);
    await tester.tap(row);
    await tester.pumpAndSettle();

    expect(shownPrep(tester).lectureId, 'lecture-os-4');
    expect(find.text(he.lecturePrepPreparingTitle), findsOneWidget);
  });

  testWidgets('opened from another tab, "back" returns to that tab', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(tab(he.navCourses));
    await tester.pumpAndSettle();
    expect(title(he.screenCourses), findsOneWidget);

    // What M2's course page will do for a past lecture.
    final context = tester.element(title(he.screenCourses));
    final pushed = GoRouter.of(
      context,
    ).push<void>(AppRoutes.lectureSummary('lecture-ds-5'));
    await tester.pumpAndSettle();
    expect(shownPrep(tester).lectureId, 'lecture-ds-5');
    expect(find.text(he.lecturePrepPartialLabel), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await pushed;
    expect(title(he.screenCourses), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      2,
    );
  });

  testWidgets('a deep link opens the summary, with a way home', (tester) async {
    await pumpApp(
      tester,
      initialLocation: AppRoutes.lectureSummary('lecture-ds-7'),
    );
    expect(shownPrep(tester).lectureId, 'lecture-ds-7');
    expect(find.text(he.lecturePrepHeaderNoCourse(7, 'עצים')), findsOneWidget);
    expect(find.byType(BackButton), findsNothing);

    await tester.tap(find.byTooltip(he.lecturePrepBackHome));
    await tester.pumpAndSettle();
    expect(find.byType(MyDayScreen), findsOneWidget);
  });

  testWidgets('a deep link to a lecture that is not mine: "not found"', (
    tester,
  ) async {
    await pumpApp(
      tester,
      initialLocation: AppRoutes.lectureSummary('lecture-of-someone-else'),
    );
    expect(find.text(he.lecturePrepNotFoundTitle), findsOneWidget);
  });

  testWidgets('after importing courses (M2) the header names the course', (
    tester,
  ) async {
    final dependencies = signedInDemo();
    await tester.runAsync(() async {
      final options = await dependencies.connections.connectMoodle('noa-ok');
      final ids = [
        for (final option in (options as Ok<List<MoodleCourseOption>>).value)
          option.moodleId,
      ];
      await dependencies.connections.importCourses(ids);
    });
    await pumpApp(tester, dependencies: dependencies);
    await tester.tap(find.byType(NextLectureCard));
    await tester.pumpAndSettle();

    expect(
      find.text(he.lecturePrepHeader('מבני נתונים', 6, 'רקורסיה')),
      findsOneWidget,
    );
  });
}
