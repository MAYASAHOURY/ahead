import 'package:go_router/go_router.dart';

import 'package:ahead/app/routes.dart';
import 'package:ahead/data/app_dependencies.dart';
import 'package:ahead/features/courses/courses_routes.dart';
import 'package:ahead/features/settings/delete_data_screen.dart';
import 'package:ahead/features/settings/settings_screen.dart';

/// `/more/settings/delete-data`: the FR-17 deletion screen.
const String deleteDataPath = '${AppRoutes.settings}/delete-data';

/// M3's routes: S-10 settings and the delete-all-data screen. The paths are
/// **relative** (`settings`, `delete-data`).
///
/// Integration (Dina, central router; Sprint 01 architecture decision 1):
/// in the More branch, replace the settings placeholder under
/// `GoRoute(path: AppRoutes.more, …)` with `routes: settingsRoutes(deps)`.
List<GoRoute> settingsRoutes(AppDependencies deps) => [
  GoRoute(
    path: 'settings',
    builder: (context, state) => SettingsScreen(
      settings: deps.settings,
      connections: deps.connections,
      auth: deps.auth,
      onConnectMoodle: () => context.go(connectMoodlePath),
      onDeleteData: () => context.go(deleteDataPath),
    ),
    routes: [
      GoRoute(
        path: 'delete-data',
        builder: (context, state) => DeleteDataScreen(
          settings: deps.settings,
          onDeleted: () => context.go(AppRoutes.signIn),
        ),
      ),
    ],
  ),
];
