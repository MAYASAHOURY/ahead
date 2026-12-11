import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/features/courses/course_page_screen.dart';
import 'package:ahead/features/courses/courses_strings.dart';
import 'package:ahead/features/courses/my_courses_screen.dart';

import '../../fakes/fakes.dart';
import '../auth/auth_test_helpers.dart';

void main() {
  late FakeConnectionsRepository connections;
  late FakeCoursesRepository courses;

  setUp(() {
    connections = FakeConnectionsRepository();
    courses = FakeCoursesRepository(connections: connections);
  });
  tearDown(() async {
    await courses.dispose();
    await connections.dispose();
  });

  Future<void> importBoth() async {
    await connections.connectMoodle('noa-ok');
    await connections.importCourses(['moodle-101', 'moodle-202']);
  }

  group('MyCoursesScreen (PRD M2 US-M2-3), Hebrew RTL', () {
    testWidgets('empty: not connected → connect action', (tester) async {
      var connect = 0;
      await pumpScreenHe(
        tester,
        MyCoursesScreen(
          courses: courses,
          onConnect: () => connect++,
          onOpenCourse: (_) {},
        ),
      );
      await settle(tester);
      expect(find.text(CoursesStrings.notConnectedTitle), findsOneWidget);
      await tapVisible(tester, find.text(CoursesStrings.connectAction));
      expect(connect, 1);
    });

    testWidgets('normal: imported courses, tap opens the course page', (
      tester,
    ) async {
      await tester.runAsync(importBoth);
      String? opened;
      var add = 0;
      await pumpScreenHe(
        tester,
        MyCoursesScreen(
          courses: courses,
          onConnect: () => add++,
          onOpenCourse: (id) => opened = id,
        ),
      );
      await settle(tester);
      expect(find.text('מבני נתונים'), findsOneWidget);
      expect(find.text('מערכות הפעלה'), findsOneWidget);
      await tapVisible(tester, find.text('מערכות הפעלה'));
      expect(opened, 'course-os');
      await tapVisible(tester, find.text(CoursesStrings.addCourses));
      expect(add, 1);
    });

    testWidgets('accessibility and 200% text (NFR-8)', (tester) async {
      await tester.runAsync(importBoth);
      final handle = tester.ensureSemantics();
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpScreenHe(
        tester,
        MyCoursesScreen(
          courses: courses,
          onConnect: () {},
          onOpenCourse: (_) {},
        ),
      );
      await settle(tester);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  });

  group('CoursePageScreen (S-4, FR-19), Hebrew RTL', () {
    testWidgets('normal: lectures, materials and assignments of the course', (
      tester,
    ) async {
      await tester.runAsync(importBoth);
      await pumpScreenHe(
        tester,
        CoursePageScreen(courses: courses, courseId: 'course-ds'),
      );
      await settle(tester);
      expect(find.text('מבני נתונים'), findsOneWidget); // app bar
      expect(
        find.text(CoursesStrings.lectureTitle(6, 'רקורסיה')),
        findsOneWidget,
      );
      expect(find.text(CoursesStrings.lectureTitle(7, 'עצים')), findsOneWidget);
      expect(find.text('מצגת הרצאה 6'), findsOneWidget);
      expect(find.text('מטלה 2'), findsOneWidget);
      // Nothing from the other course.
      expect(find.textContaining('תזמון תהליכים'), findsNothing);
      expect(find.text('דוח מעבדה'), findsNothing);
    });

    testWidgets('edge: a course that is not mine → not found (NFR-5)', (
      tester,
    ) async {
      await tester.runAsync(importBoth);
      await pumpScreenHe(
        tester,
        CoursePageScreen(courses: courses, courseId: 'someone-elses-course'),
      );
      await settle(tester);
      expect(find.text(CoursesStrings.courseNotFoundTitle), findsOneWidget);
    });

    testWidgets('accessibility and 200% text (NFR-8)', (tester) async {
      await tester.runAsync(importBoth);
      final handle = tester.ensureSemantics();
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpScreenHe(
        tester,
        CoursePageScreen(courses: courses, courseId: 'course-ds'),
      );
      await settle(tester);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      handle.dispose();
    });
  });
}
