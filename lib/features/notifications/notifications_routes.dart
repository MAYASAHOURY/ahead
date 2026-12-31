import 'dart:async';

import 'package:go_router/go_router.dart';

import 'package:ahead/app/app_scope.dart';
import 'package:ahead/app/routes.dart';
import 'package:ahead/features/notifications/notifications_screen.dart';

/// F3's route: S-6 at `/notifications`, a child of My Day so the bell opens
/// it in one tap and "back" returns there (NFR-12). The repository comes
/// from [AppScope].
GoRoute notificationsRoute() => GoRoute(
  // A child of '/': go_router wants the segment without the leading '/'.
  path: AppRoutes.notifications.substring(1),
  builder: (context, state) => NotificationsScreen(
    repository: AppScope.of(context).notifications,
    // S-9 and S-7 open above the list, so "back" returns to it.
    onOpenPractice: (lectureId) =>
        unawaited(context.push<void>(AppRoutes.practiceFor(lectureId))),
    onOpenSummary: (lectureId) =>
        unawaited(context.push<void>(AppRoutes.lectureSummary(lectureId))),
    // The assignments tab, where the reminder's or the moved deadline's
    // assignment is listed with its date.
    onOpenAssignments: () => context.go(AppRoutes.assignments),
  ),
);
