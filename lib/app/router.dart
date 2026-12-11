import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:ahead/app/placeholder_screen.dart';
import 'package:ahead/app/routes.dart';
import 'package:ahead/app/shell_scaffold.dart';
import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/auth/auth_gate.dart';
import 'package:ahead/features/auth/auth_routes.dart';
import 'package:ahead/features/auth/sign_out_tile.dart';
import 'package:ahead/features/courses/courses_routes.dart';

/// Id of the placeholder course until course data arrives (Maya's contract).
const String kSampleCourseId = 'sample';

/// Builds the app router. My Day (`/`) is home; every screen S-1…S-10 has a
/// placeholder route. Real screens replace the placeholders feature by feature.
///
/// With [auth] (M1, Maya), S-1 sign-in/sign-up are the real screens and the
/// auth gate is on: signed-out users only see S-1. Without it (shell tests),
/// the router behaves as before.
///
/// With [connections] and [courses] (M2, Maya), the "קורסים" tab shows the
/// real my-courses, connect-Moodle and course-page screens.
GoRouter createAppRouter({
  String initialLocation = AppRoutes.myDay,
  AuthRepository? auth,
  ConnectionsRepository? connections,
  CoursesRepository? courses,
}) {
  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: auth == null ? null : AuthStateListenable(auth),
    redirect: auth == null
        ? null
        : (context, state) => authRedirect(
            signedIn: auth.currentUser != null,
            location: state.matchedLocation,
          ),
    routes: [
      if (auth == null)
        GoRoute(
          path: AppRoutes.signIn,
          builder: (context, state) =>
              _Placeholder(title: (l10n) => l10n.screenSignIn),
        )
      else
        ...authRoutes(auth),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) =>
            ShellScaffold(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.myDay,
                builder: (context, state) => const _MyDayPlaceholder(),
                routes: [
                  GoRoute(
                    path: _child(AppRoutes.notifications),
                    builder: (context, state) =>
                        _Placeholder(title: (l10n) => l10n.screenNotifications),
                  ),
                  GoRoute(
                    path: _child(AppRoutes.summary),
                    builder: (context, state) =>
                        _Placeholder(title: (l10n) => l10n.screenSummary),
                  ),
                  GoRoute(
                    path: _child(AppRoutes.lectureMode),
                    builder: (context, state) =>
                        _Placeholder(title: (l10n) => l10n.screenLectureMode),
                  ),
                  GoRoute(
                    path: _child(AppRoutes.practice),
                    builder: (context, state) =>
                        _Placeholder(title: (l10n) => l10n.screenPractice),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.calendar,
                builder: (context, state) =>
                    _Placeholder(title: (l10n) => l10n.screenCalendar),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              if (connections != null && courses != null)
                coursesRoute(connections: connections, courses: courses)
              else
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
            routes: [
              GoRoute(
                path: AppRoutes.assignments,
                builder: (context, state) =>
                    _Placeholder(title: (l10n) => l10n.screenAssignments),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.more,
                builder: (context, state) => _MorePlaceholder(auth: auth),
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

class _MorePlaceholder extends StatelessWidget {
  const _MorePlaceholder({this.auth});

  /// When set (M1), "יציאה מהחשבון" replaces the sign-in shortcut.
  final AuthRepository? auth;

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
        if (auth case final auth?)
          SignOutTile(auth: auth)
        else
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
