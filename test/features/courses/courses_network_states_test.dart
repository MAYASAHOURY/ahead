import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/courses/connect_moodle_screen.dart';
import 'package:ahead/features/courses/course_page_screen.dart';
import 'package:ahead/features/courses/my_courses_screen.dart';

import '../../fakes/fakes.dart';
import '../auth/auth_test_helpers.dart';

/// Moodle is unreachable while the token is checked.
class _UnreachableConnections extends FakeConnectionsRepository {
  @override
  Future<Result<List<MoodleCourseOption>>> connectMoodle(String token) async =>
      const Err(DomainError(DomainErrorKind.network));
}

/// Emits fixed snapshots, so a test can show states the demo data never has.
class _ScriptedCourses implements CoursesRepository {
  _ScriptedCourses({this.myCourses = const [], this.coursePage});

  /// One entry per subscription; the last one repeats.
  final List<Snapshot<List<Course>>> myCourses;
  final Snapshot<CoursePage>? coursePage;
  int subscriptions = 0;

  @override
  Stream<Snapshot<List<Course>>> watchMyCourses() {
    final i = subscriptions++;
    return Stream.value(
      myCourses[i < myCourses.length ? i : myCourses.length - 1],
    );
  }

  @override
  Stream<Snapshot<CoursePage>> watchCoursePage(String courseId) =>
      Stream.value(coursePage!);
}

void main() {
  const course = Course(
    id: 'course-ds',
    moodleId: 'moodle-101',
    name: 'מבני נתונים',
  );
  final sync = SyncInfo(lastUpdated: DateTime(2026, 12, 13, 9, 5));

  group('M2 network states (NFR-10, NFR-13), Hebrew RTL', () {
    testWidgets('no connection while checking the token: message, not saved', (
      tester,
    ) async {
      final connections = _UnreachableConnections();
      final courses = FakeCoursesRepository(connections: connections);
      addTearDown(() async {
        await courses.dispose();
        await connections.dispose();
      });
      await pumpScreenHe(
        tester,
        ConnectMoodleScreen(
          connections: connections,
          courses: courses,
          onDone: () => fail('must not continue without a connection'),
        ),
      );
      await enter(tester, he.coursesTokenLabel, 'noa-ok');
      await tapVisible(tester, primaryButton(he.coursesCheckToken));
      await settle(tester);

      expect(find.text(he.coursesErrorNetwork), findsOneWidget);
      // A network failure is not reported as a wrong token.
      expect(find.text(he.coursesTokenInvalid), findsNothing);
      expect(find.text(he.coursesChooseTitle), findsNothing);
      expect(connections.isMoodleConnected, isFalse);
      // Still on the token step, ready for another try.
      expect(
        tester
            .widget<AheadPrimaryButton>(
              find.widgetWithText(AheadPrimaryButton, he.coursesCheckToken),
            )
            .onPressed,
        isNotNull,
      );
    });

    testWidgets('my courses failed: message, then "try again" loads them', (
      tester,
    ) async {
      final courses = _ScriptedCourses(
        myCourses: [
          const Failed(DomainError(DomainErrorKind.network)),
          Ready(const [course], sync: sync),
        ],
      );
      await pumpScreenHe(
        tester,
        MyCoursesScreen(
          courses: courses,
          onConnect: () {},
          onOpenCourse: (_) {},
        ),
      );
      await settle(tester);
      expect(find.byType(AheadErrorState), findsOneWidget);
      expect(find.text(he.coursesErrorNetwork), findsOneWidget);
      expect(find.text(course.name), findsNothing);

      await tapVisible(tester, find.text(he.retryAction));
      await settle(tester);
      expect(courses.subscriptions, 2);
      expect(find.byType(AheadErrorState), findsNothing);
      expect(find.text(course.name), findsOneWidget);
    });

    testWidgets('course page offline: bar with last update, content stays', (
      tester,
    ) async {
      Future<void> pumpPage({required bool isOffline}) => pumpScreenHe(
        tester,
        CoursePageScreen(
          key: ValueKey(isOffline),
          courses: _ScriptedCourses(
            coursePage: Ready(
              const CoursePage(
                course: course,
                lectures: [],
                materials: [],
                assignments: [],
              ),
              sync: SyncInfo(
                lastUpdated: sync.lastUpdated,
                isOffline: isOffline,
              ),
            ),
          ),
          courseId: course.id,
        ),
      );

      await pumpPage(isOffline: true);
      await settle(tester);
      expect(find.byType(AheadOfflineBanner), findsOneWidget);
      expect(find.textContaining('אין חיבור'), findsOneWidget);
      expect(find.textContaining('9:05'), findsOneWidget);
      expect(find.text(course.name), findsOneWidget);
      expect(find.text(he.coursesLecturesHeader), findsOneWidget);

      await pumpPage(isOffline: false);
      await settle(tester);
      expect(find.byType(AheadOfflineBanner), findsNothing);
    });
  });
}
