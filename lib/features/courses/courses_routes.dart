import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'package:ahead/app/routes.dart';
import 'package:ahead/data/app_dependencies.dart';
import 'package:ahead/features/courses/connect_moodle_screen.dart';
import 'package:ahead/features/courses/course_page_screen.dart';
import 'package:ahead/features/courses/my_courses_screen.dart';

/// `/courses/connect`: the Moodle connection flow (PRD M2 §6).
const String connectMoodlePath = '${AppRoutes.courses}/connect';

/// M2's routes for the "קורסים" tab: my courses, connect Moodle, course page.
/// `connect` is listed before `:courseId` so it is never read as a course id.
///
/// Integration (Dina, central router; Sprint 01 architecture decision 1):
/// replace the courses placeholder in the courses `StatefulShellBranch` with
/// `routes: coursesRoutes(deps)`.
List<GoRoute> coursesRoutes(AppDependencies deps) => [
  GoRoute(
    path: AppRoutes.courses,
    builder: (context, state) => MyCoursesScreen(
      courses: deps.courses,
      onConnect: () => context.go(connectMoodlePath),
      onOpenCourse: (id) => context.go(AppRoutes.course(id)),
    ),
    routes: [
      GoRoute(
        path: 'connect',
        builder: (context, state) => ConnectMoodleScreen(
          connections: deps.connections,
          courses: deps.courses,
          onDone: () => context.go(AppRoutes.courses),
        ),
      ),
      GoRoute(
        path: ':courseId',
        builder: (context, state) => CoursePageScreen(
          key: ValueKey(state.pathParameters['courseId']),
          courses: deps.courses,
          courseId: state.pathParameters['courseId']!,
          // Pushed above the tabs, so Back returns to this course.
          onOpenLecture: (id) =>
              unawaited(context.push<void>(AppRoutes.lectureSummary(id))),
        ),
      ),
    ],
  ),
];
