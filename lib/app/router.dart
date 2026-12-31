import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:ahead/app/more_screen.dart';
import 'package:ahead/app/placeholder_screen.dart';
import 'package:ahead/app/planned_screen.dart';
import 'package:ahead/app/routes.dart';
import 'package:ahead/app/shell_scaffold.dart';
import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/data/app_dependencies.dart';
import 'package:ahead/features/assignments/assignments_routes.dart';
import 'package:ahead/features/auth/auth_gate.dart';
import 'package:ahead/features/auth/auth_routes.dart';
import 'package:ahead/features/courses/courses_routes.dart';
import 'package:ahead/features/lecture_mode/lecture_mode_routes.dart';
import 'package:ahead/features/lecture_prep/lecture_prep_routes.dart';
import 'package:ahead/features/my_day/my_day_routes.dart';
import 'package:ahead/features/notifications/notifications_routes.dart';
import 'package:ahead/features/practice/practice_routes.dart';
import 'package:ahead/features/settings/settings_routes.dart';

/// Id of the placeholder course until course data arrives (Maya's contract).
const String kSampleCourseId = 'sample';

/// Builds the app router. My Day (`/`) is home; every screen S-1…S-10 has a
/// route. Each feature exports a `List<GoRoute>` that is added here, under
/// the right branch (Sprint 01 plan §3).
///
/// With [dependencies] all six Sprint 01 features are real: M1 sign-in and
/// sign-up ([authRoutes], with [authRedirect] keeping signed-out users on
/// S-1), D1 My Day, M2 courses ([coursesRoutes]), D2 assignments, D3 the
/// lecture summary and M3 settings ([settingsRoutes]), and so are F1 lecture
/// mode (S-8, [lectureModeRoute]), F2 explanations and practice (S-9,
/// [practiceRoute]) and F3 notifications (S-6, [notificationsRoute]). The
/// calendar (S-3) is not in the demo yet: it shows [PlannedScreen].
/// [authChanges] re-runs the redirect on sign-in/sign-out; the caller owns
/// and disposes it. Without dependencies (shell tests) there is no gate and
/// S-1 is a placeholder.
GoRouter createAppRouter({
  String initialLocation = AppRoutes.myDay,
  AppDependencies? dependencies,
  Listenable? authChanges,
}) {
  // One key per router: full-screen routes above the shell (D3's S-7) name
  // it as their parentNavigatorKey.
  final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: initialLocation,
    refreshListenable: authChanges,
    redirect: dependencies == null
        ? null
        : (context, state) => authRedirect(
            signedIn: dependencies.auth.currentUser != null,
            location: state.matchedLocation,
          ),
    routes: [
      if (dependencies != null)
        ...authRoutes(dependencies)
      else
        GoRoute(
          path: AppRoutes.signIn,
          builder: (context, state) =>
              _Placeholder(title: (l10n) => l10n.screenSignIn),
        ),
      // D3: S-7 per lecture, full screen above the shell, reachable from any
      // tab with push.
      if (dependencies != null)
        ...lecturePrepRoutes(parentNavigatorKey: rootNavigatorKey),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ShellScaffold(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: dependencies != null
                // D1: the real My Day; its repository comes from AppScope.
                // S-7 is D3's root route (above), not a child here.
                ? myDayRoutes(
                    routes: _myDayChildren(
                      withSummary: false,
                      withNotifications: true,
                      withLectureMode: true,
                      withPractice: true,
                    ),
                  )
                : [
                    GoRoute(
                      path: AppRoutes.myDay,
                      builder: (context, state) => const _MyDayPlaceholder(),
                      routes: _myDayChildren(withSummary: true),
                    ),
                  ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.calendar,
                builder: (context, state) =>
                    _Planned(title: (l10n) => l10n.screenCalendar),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: dependencies != null
                // M2: my courses, connect Moodle and the course page.
                ? coursesRoutes(dependencies)
                : [
                    GoRoute(
                      path: AppRoutes.courses,
                      builder: (context, state) => const _CoursesPlaceholder(),
                      routes: [
                        GoRoute(
                          path: ':courseId',
                          builder: (context, state) =>
                              _Placeholder(title: (l10n) => l10n.screenCourse),
                        ),
                      ],
                    ),
                  ],
          ),
          StatefulShellBranch(
            routes: dependencies != null
                // D2: the real assignments screen (repository from AppScope).
                ? assignmentsRoutes()
                : [
                    GoRoute(
                      path: AppRoutes.assignments,
                      builder: (context, state) =>
                          _Placeholder(title: (l10n) => l10n.screenAssignments),
                    ),
                  ],
          ),
          StatefulShellBranch(
            routes: [
              if (dependencies != null)
                // M3: S-10 settings and delete-all-data under "עוד".
                GoRoute(
                  path: AppRoutes.more,
                  builder: (context, state) =>
                      MoreScreen(auth: dependencies.auth),
                  routes: settingsRoutes(dependencies),
                )
              else
                GoRoute(
                  path: AppRoutes.more,
                  builder: (context, state) => const _MorePlaceholder(),
                  routes: [
                    GoRoute(
                      path: 'settings',
                      builder: (context, state) =>
                          _Placeholder(title: (l10n) => l10n.screenSettings),
                    ),
                  ],
                ),
            ],
          ),
        ],
      ),
    ],
  );
}

/// Screens opened from My Day (S-6…S-9), one tap each. The S-7 placeholder
/// is only for the bare shell ([withSummary]); with dependencies S-7 is D3's
/// `/summary/:lectureId`. [withNotifications], [withLectureMode] and
/// [withPractice] give F3's real S-6, F1's real S-8 and F2's real S-9
/// (`/practice/:lectureId`, opened from S-8 and S-6), which need the
/// repositories; the bare shell keeps their planned screens
/// ([PlannedScreen]).
List<RouteBase> _myDayChildren({
  required bool withSummary,
  bool withNotifications = false,
  bool withLectureMode = false,
  bool withPractice = false,
}) => [
  if (withNotifications)
    notificationsRoute()
  else
    GoRoute(
      path: _child(AppRoutes.notifications),
      builder: (context, state) =>
          _Planned(title: (l10n) => l10n.screenNotifications),
    ),
  if (withSummary)
    GoRoute(
      path: _child(AppRoutes.summary),
      builder: (context, state) =>
          _Placeholder(title: (l10n) => l10n.screenSummary),
    ),
  if (withLectureMode)
    lectureModeRoute()
  else
    GoRoute(
      path: _child(AppRoutes.lectureMode),
      builder: (context, state) =>
          _Planned(title: (l10n) => l10n.screenLectureMode),
    ),
  if (withPractice)
    practiceRoute()
  else
    GoRoute(
      path: _child(AppRoutes.practice),
      builder: (context, state) =>
          _Planned(title: (l10n) => l10n.screenPractice),
    ),
];

/// Turns an absolute child path ('/notifications') into the relative segment
/// go_router expects under '/'.
String _child(String absolutePath) => absolutePath.substring(1);

class _Placeholder extends StatelessWidget {
  const _Placeholder({required this.title});

  final String Function(AppLocalizations l10n) title;

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(title: title(AppLocalizations.of(context)));
  }
}

class _Planned extends StatelessWidget {
  const _Planned({required this.title});

  final String Function(AppLocalizations l10n) title;

  @override
  Widget build(BuildContext context) {
    return PlannedScreen(title: title(AppLocalizations.of(context)));
  }
}

/// S-2 placeholder: the hub to S-6…S-9 (1 tap each) until the real My Day
/// dashboard lands (Week 2).
class _MyDayPlaceholder extends StatelessWidget {
  const _MyDayPlaceholder();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PlaceholderScreen(
      title: l10n.screenMyDay,
      actions: [
        IconButton(
          icon: const Icon(Icons.notifications_outlined),
          tooltip: l10n.screenNotifications,
          onPressed: () => context.go(AppRoutes.notifications),
        ),
      ],
      children: [
        AheadSectionHeader(title: l10n.homeShortcutsHeader),
        AheadListTile(
          leadingIcon: Icons.menu_book_outlined,
          title: l10n.screenSummary,
          onTap: () => context.go(AppRoutes.summary),
        ),
        AheadListTile(
          leadingIcon: Icons.co_present_outlined,
          title: l10n.screenLectureMode,
          onTap: () => context.go(AppRoutes.lectureMode),
        ),
        AheadListTile(
          leadingIcon: Icons.quiz_outlined,
          title: l10n.screenPractice,
          onTap: () => context.go(AppRoutes.practice),
        ),
      ],
    );
  }
}

class _CoursesPlaceholder extends StatelessWidget {
  const _CoursesPlaceholder();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PlaceholderScreen(
      title: l10n.screenCourses,
      children: [
        AheadListTile(
          leadingIcon: Icons.school_outlined,
          title: l10n.sampleCourse,
          onTap: () => context.go(AppRoutes.course(kSampleCourseId)),
        ),
      ],
    );
  }
}

/// The bare shell's "עוד" (no dependencies): settings and a shortcut to the
/// S-1 placeholder. With dependencies the tab is [MoreScreen].
class _MorePlaceholder extends StatelessWidget {
  const _MorePlaceholder();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PlaceholderScreen(
      title: l10n.screenMore,
      children: [
        AheadListTile(
          leadingIcon: Icons.settings_outlined,
          title: l10n.screenSettings,
          onTap: () => context.go(AppRoutes.settings),
        ),
        AheadListTile(
          leadingIcon: Icons.login,
          title: l10n.screenSignIn,
          // The sign-in screen returns no result; nothing to await.
          onTap: () => unawaited(context.push<void>(AppRoutes.signIn)),
        ),
      ],
    );
  }
}
