import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'package:ahead/app/routes.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/courses/connect_moodle_screen.dart';
import 'package:ahead/features/courses/course_page_screen.dart';
import 'package:ahead/features/courses/my_courses_screen.dart';

/// `/courses/connect`: the Moodle connection flow (PRD M2 §6).
const String connectMoodlePath = '${AppRoutes.courses}/connect';

/// The "קורסים" tab's routes: my courses, connect Moodle, course page.
/// `connect` is listed before `:courseId` so it is never read as a course id.
GoRoute coursesRoute({
  required ConnectionsRepository connections,
  required CoursesRepository courses,
}) => GoRoute(
  path: AppRoutes.courses,
  builder: (context, state) => MyCoursesScreen(
    courses: courses,
    onConnect: () => context.go(connectMoodlePath),
    onOpenCourse: (id) => context.go(AppRoutes.course(id)),
  ),
  routes: [
    GoRoute(
      path: 'connect',
      builder: (context, state) => ConnectMoodleScreen(
        connections: connections,
        courses: courses,
        onDone: () => context.go(AppRoutes.courses),
      ),
    ),
    GoRoute(
      path: ':courseId',
      builder: (context, state) => CoursePageScreen(
        key: ValueKey(state.pathParameters['courseId']),
        courses: courses,
        courseId: state.pathParameters['courseId']!,
      ),
    ),
  ],
);
