import 'package:go_router/go_router.dart';

import 'package:ahead/app/routes.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/auth/auth_gate.dart';
import 'package:ahead/features/auth/sign_in_screen.dart';
import 'package:ahead/features/auth/sign_up_screen.dart';

/// The S-1 sign-in and sign-up routes (full screen, outside the tab shell).
/// The app router adds these and uses [authRedirect] as its `redirect`.
List<RouteBase> authRoutes(AuthRepository auth) => [
  GoRoute(
    path: AppRoutes.signIn,
    builder: (context, state) =>
        SignInScreen(auth: auth, onGoToSignUp: () => context.go(signUpPath)),
  ),
  GoRoute(
    path: signUpPath,
    builder: (context, state) => SignUpScreen(
      auth: auth,
      onGoToSignIn: () => context.go(AppRoutes.signIn),
    ),
  ),
];
