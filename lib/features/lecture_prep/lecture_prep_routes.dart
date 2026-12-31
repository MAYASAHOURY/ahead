import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'package:ahead/app/app_scope.dart';
import 'package:ahead/app/routes.dart';
import 'package:ahead/features/lecture_prep/lecture_prep_screen.dart';

/// D3's route: S-7 at `/summary/:lectureId` (PRD D3 §7). It sits on the root
/// navigator ([parentNavigatorKey]), above the tab shell, so any tab (My Day,
/// M2's course page) can `push` it and "back" returns to where it came from.
/// Repositories come from [AppScope].
List<GoRoute> lecturePrepRoutes({
  required GlobalKey<NavigatorState> parentNavigatorKey,
}) => [
  GoRoute(
    path: '${AppRoutes.summary}/:lectureId',
    parentNavigatorKey: parentNavigatorKey,
    builder: (context, state) {
      final dependencies = AppScope.of(context);
      return LecturePrepScreen(
        lectureId: state.pathParameters['lectureId']!,
        lectures: dependencies.lectures,
        courses: dependencies.courses,
        // S-8 lives in My Day's branch: "back" from it returns to My Day.
        onOpenLectureMode: () => context.go(AppRoutes.lectureMode),
        // Opened from a deep link: nothing to go back to, so offer My Day.
        onBackHome: context.canPop() ? null : () => context.go(AppRoutes.myDay),
      );
    },
  ),
];
