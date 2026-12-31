import 'dart:async';

import 'package:go_router/go_router.dart';

import 'package:ahead/app/app_scope.dart';
import 'package:ahead/app/routes.dart';
import 'package:ahead/features/practice/practice_memory.dart';
import 'package:ahead/features/practice/practice_screen.dart';

/// F2's route: S-9 at `/practice/:lectureId`, in My Day's branch. Lecture
/// mode (S-8) pushes it, so "back" returns to the lecture. Repositories come
/// from [AppScope]; answers are remembered per account for the app session.
GoRoute practiceRoute() => GoRoute(
  path: '${AppRoutes.practice.substring(1)}/:lectureId',
  builder: (context, state) {
    final dependencies = AppScope.of(context);
    final lectureId = state.pathParameters['lectureId']!;
    return PracticeScreen(
      lectureId: lectureId,
      practice: dependencies.practice,
      lectures: dependencies.lectures,
      courses: dependencies.courses,
      memory: PracticeMemory.forAccount(dependencies.auth.currentUser?.id),
      onOpenCourse: (courseId) => context.go(AppRoutes.course(courseId)),
      // S-7 lists the lecture's original materials; "back" returns here.
      onOpenMaterials: () =>
          unawaited(context.push<void>(AppRoutes.lectureSummary(lectureId))),
    );
  },
);
