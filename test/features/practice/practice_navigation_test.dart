import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/app/app.dart';
import 'package:ahead/app/routes.dart';
import 'package:ahead/data/app_dependencies.dart';
import 'package:ahead/data/fake/fake.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/courses/course_page_screen.dart';
import 'package:ahead/features/lecture_mode/lecture_mode_screen.dart';
import 'package:ahead/features/lecture_prep/lecture_prep_screen.dart';
import 'package:ahead/features/my_day/my_day_screen.dart';
import 'package:ahead/features/practice/practice_screen.dart';
import 'package:ahead/features/practice/practice_sections.dart';

import '../../helpers/pump_he.dart';
import 'practice_test_helpers.dart' show he;

var _accounts = 0;

/// The demo app, signed in, on the device clock. The demo always has a
/// lecture on (Data Structures 6), and last week's lecture 5 has a ready, a
/// failed and a preparing explanation. Each call is a new account, so the
/// answers S-9 remembers for the app session start empty in every test.
AppDependencies signedInDemo() {
  final demo = AppDependencies.demo(latency: Duration.zero);
  return AppDependencies(
    auth: FakeAuthRepository(
      signedInAs: AppUser(
        id: 'u-practice-nav-${_accounts++}',
        email: 'noa@example.com',
        name: 'נועה',
      ),
    ),
    connections: demo.connections,
    courses: demo.courses,
    myDay: demo.myDay,
    lectures: demo.lectures,
    assignments: demo.assignments,
    settings: demo.settings,
    lectureMode: demo.lectureMode,
    practice: demo.practice,
    notifications: demo.notifications,
  );
}

/// Pumps the demo app. With [withCourses] the student has connected Moodle
/// (demo input) and imported both of Noa's courses first (M2).
Future<void> pumpApp(
  WidgetTester tester, {
  String initialLocation = AppRoutes.myDay,
  Size size = kPhoneSize,
  bool withCourses = false,
}) async {
  usePhoneView(tester, size: size);
  final deps = signedInDemo();
  if (withCourses) {
    // The fake's delay is a real timer, outside the test's fake clock.
    await tester.runAsync(() async {
      await deps.connections.connectMoodle(
        FakeConnectionsRepository.validDemoInput,
      );
      await deps.connections.importCourses(['moodle-101', 'moodle-202']);
    });
  }
  await tester.pumpWidget(
    AheadApp(dependencies: deps, initialLocation: initialLocation),
  );
  await tester.pumpAndSettle();
}

Finder title(String text) =>
    find.descendant(of: find.byType(AppBar), matching: find.text(text));

Finder card(String markId) =>
    find.byKey(ValueKey('practice.explanation.$markId'));

/// S-9 in the integrated app: from lecture mode (S-8), and by its own
/// address, which the "explanation ready" notification (S-6) will use.
void main() {
  testWidgets('lecture mode → S-9 of that lecture; back to S-8, then home', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(const ValueKey('my-day.open-lecture-mode')));
    await tester.pumpAndSettle();
    expect(find.byType(LectureModeScreen), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('lecture-mode.mark-button')));
    await tester.pumpAndSettle();
    final practice = find.byKey(const ValueKey('lecture-mode.open-practice'));
    await tester.ensureVisible(practice);
    await tester.pumpAndSettle();
    await tester.tap(practice);
    await tester.pumpAndSettle();

    expect(find.byType(PracticeScreen), findsOneWidget);
    expect(title(he.screenPractice), findsOneWidget);
    expect(find.text(he.practiceHeaderLine(6, 'רקורסיה')), findsOneWidget);
    expect(find.text(he.practiceMarkedCount(1)), findsOneWidget);
    // The mark just made has its explanation (demo content).
    expect(find.textContaining('פונקציה רקורסיבית'), findsOneWidget);
    expect(find.byType(DemoContentLabel), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(LectureModeScreen), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(MyDayScreen), findsOneWidget);
  });

  testWidgets('/practice/lecture-ds-5: ready, failed and preparing', (
    tester,
  ) async {
    await pumpApp(
      tester,
      initialLocation: AppRoutes.practiceFor('lecture-ds-5'),
      size: const Size(360, 3200),
      withCourses: true,
    );
    expect(find.byType(PracticeScreen), findsOneWidget);
    expect(find.text('מבני נתונים'), findsOneWidget);
    expect(
      find.text(he.practiceHeaderLine(5, 'רשימות מקושרות')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: card('mark-ds-5-s4'),
        matching: find.textContaining('שומר ערך ומצביע'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: card('mark-ds-5-s9'),
        matching: find.text(he.practiceFailedTitle),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: card('mark-ds-5-s15'),
        matching: find.text(he.practicePreparingTitle),
      ),
      findsOneWidget,
    );

    // Answer the first question of slide 4: feedback at once.
    final first = find.byKey(
      const ValueKey('practice.option.question-mark-ds-5-s4-1.2'),
    );
    await tester.tap(first);
    await tester.pumpAndSettle();
    expect(find.text(he.practiceFeedbackCorrect), findsOneWidget);

    // Try slide 9 again: its explanation arrives.
    await tester.tap(find.byKey(const ValueKey('practice.retry')));
    await tester.pumpAndSettle();
    expect(find.text(he.practiceFailedTitle), findsNothing);
    expect(
      find.descendant(
        of: card('mark-ds-5-s9'),
        matching: find.textContaining('שקופית 9:'),
      ),
      findsOneWidget,
    );

    // "Back" from the address goes home.
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(MyDayScreen), findsOneWidget);
  });

  testWidgets('"לחומרי ההרצאה" opens S-7; back returns to S-9', (tester) async {
    await pumpApp(
      tester,
      initialLocation: AppRoutes.practiceFor('lecture-ds-5'),
      size: const Size(360, 3200),
    );
    await tester.tap(find.text(he.practiceOpenMaterials));
    await tester.pumpAndSettle();
    expect(find.byType(LecturePrepScreen), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(PracticeScreen), findsOneWidget);
  });

  testWidgets('no marks: "לעמוד הקורס" opens the course page', (tester) async {
    await pumpApp(
      tester,
      initialLocation: AppRoutes.practiceFor('lecture-os-4'),
      withCourses: true,
    );
    expect(find.text(he.practiceEmptyTitle), findsOneWidget);
    await tester.tap(find.text(he.practiceOpenCourse));
    await tester.pumpAndSettle();
    final page = tester.widget<CoursePageScreen>(find.byType(CoursePageScreen));
    expect(page.courseId, 'course-os');
  });

  testWidgets('no marks, Moodle not connected yet: no way to a course page', (
    tester,
  ) async {
    await pumpApp(
      tester,
      initialLocation: AppRoutes.practiceFor('lecture-os-4'),
    );
    expect(find.text(he.practiceEmptyTitle), findsOneWidget);
    expect(find.text(he.practiceOpenCourse), findsNothing);
  });

  testWidgets('a lecture that is not the student\'s: "not found"', (
    tester,
  ) async {
    await pumpApp(
      tester,
      initialLocation: AppRoutes.practiceFor('lecture-unknown'),
    );
    expect(find.byType(PracticeScreen), findsOneWidget);
    expect(find.text(he.practiceNotFoundTitle), findsOneWidget);
  });
}
