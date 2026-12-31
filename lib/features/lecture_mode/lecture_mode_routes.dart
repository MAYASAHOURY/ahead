import 'dart:async';

import 'package:go_router/go_router.dart';

import 'package:ahead/app/app_scope.dart';
import 'package:ahead/app/routes.dart';
import 'package:ahead/features/lecture_mode/lecture_mode_screen.dart';

/// F1's route: S-8 lecture mode at `/lecture-mode`, a child of My Day so it is
/// one tap from home and "back" returns there (NFR-12). The repository comes
/// from [AppScope].
GoRoute lectureModeRoute() => GoRoute(
  // A child of '/': go_router wants the segment without the leading '/'.
  path: AppRoutes.lectureMode.substring(1),
  builder: (context, state) => LectureModeScreen(
    repository: AppScope.of(context).lectureMode,
    // S-9 opens above lecture mode, so "back" returns to the lecture.
    onOpenPractice: (lectureId) =>
        unawaited(context.push<void>(AppRoutes.practiceFor(lectureId))),
  ),
);
