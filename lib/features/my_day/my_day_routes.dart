import 'dart:async';

import 'package:go_router/go_router.dart';

import 'package:ahead/app/app_scope.dart';
import 'package:ahead/app/routes.dart';
import 'package:ahead/features/my_day/my_day_screen.dart';

/// D1's route: S-2 "היום שלי" at `/`, the home of the בית branch. The
/// repository comes from [AppScope] (PRD D1 §11). [routes] are the screens
/// opened from My Day (S-6…S-9), kept as children so each is one tap away
/// and "back" returns here (NFR-12).
List<GoRoute> myDayRoutes({List<RouteBase> routes = const []}) => [
  GoRoute(
    path: AppRoutes.myDay,
    builder: (context, state) => MyDayScreen(
      repository: AppScope.of(context).myDay,
      // F1: during a lecture, one tap to S-8; "back" returns here.
      lectureMode: AppScope.of(context).lectureMode,
      onOpenLectureMode: () => context.go(AppRoutes.lectureMode),
      // D3: S-7 opens above the shell; "back" returns here.
      onOpenSummary: (lecture) =>
          unawaited(context.push<void>(AppRoutes.lectureSummary(lecture.id))),
      onOpenAssignments: () => context.go(AppRoutes.assignments),
      // F3: S-6, with the unread count on the bell.
      notifications: AppScope.of(context).notifications,
      onOpenNotifications: () => context.go(AppRoutes.notifications),
    ),
    routes: routes,
  ),
];
