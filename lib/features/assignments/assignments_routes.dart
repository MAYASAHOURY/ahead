import 'package:go_router/go_router.dart';

import 'package:ahead/app/app_scope.dart';
import 'package:ahead/app/routes.dart';
import 'package:ahead/features/assignments/assignments_screen.dart';

/// D2's route: S-5 "מטלות" at `/assignments`, the root of the מטלות branch.
/// The repository comes from [AppScope] (PRD D2 §11).
List<GoRoute> assignmentsRoutes() => [
  GoRoute(
    path: AppRoutes.assignments,
    builder: (context, state) =>
        AssignmentsScreen(repository: AppScope.of(context).assignments),
  ),
];
