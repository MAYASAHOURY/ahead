import 'package:go_router/go_router.dart';

import 'package:ahead/app/routes.dart';
import 'package:ahead/data/app_dependencies.dart';
import 'package:ahead/features/auth/auth_gate.dart';
import 'package:ahead/features/auth/sign_in_screen.dart';
import 'package:ahead/features/auth/sign_up_screen.dart';

/// M1's routes: S-1 sign-in and sign-up (full screen, outside the tab shell).
///
/// Integration (Dina, central router; Sprint 01 architecture decision 1):
/// ```dart
/// GoRouter(
///   refreshListenable: AuthStateListenable(deps.auth),
///   redirect: (context, state) => authRedirect(
///     signedIn: deps.auth.currentUser != null,
///     location: state.matchedLocation,
///   ),
///   routes: [...authRoutes(deps), /* shell */],
/// )
/// ```
/// and `SignOutTile(auth: deps.auth)` in the More tab.
List<GoRoute> authRoutes(AppDependencies deps) => [
  GoRoute(
    path: AppRoutes.signIn,
    builder: (context, state) => SignInScreen(
      auth: deps.auth,
      onGoToSignUp: () => context.go(signUpPath),
    ),
  ),
  GoRoute(
    path: signUpPath,
    builder: (context, state) => SignUpScreen(
      auth: deps.auth,
      onGoToSignIn: () => context.go(AppRoutes.signIn),
    ),
  ),
];
