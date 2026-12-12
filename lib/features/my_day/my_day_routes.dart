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
      // D3 isn't built yet: S-7 is still a placeholder without a lecture id.
      onOpenSummary: (_) => context.go(AppRoutes.summary),
      onOpenAssignments: () => context.go(AppRoutes.assignments),
      onOpenNotifications: () => context.go(AppRoutes.notifications),
    ),
    routes: routes,
  ),
];
