import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:ahead/app/routes.dart';
import 'package:ahead/domain/domain.dart';

/// Path of the S-1 sign-up screen (outside the tab shell, like sign-in).
const String signUpPath = '/sign-up';

/// The auth gate (PRD M1 US-M1-3), as a pure decision for go_router's
/// `redirect`: signed-out users may only see sign-in and sign-up; signed-in
/// users skip them and land on My Day. Returns null to stay on [location].
String? authRedirect({required bool signedIn, required String location}) {
  final onAuthScreen = location == AppRoutes.signIn || location == signUpPath;
  if (!signedIn && !onAuthScreen) return AppRoutes.signIn;
  if (signedIn && onAuthScreen) return AppRoutes.myDay;
  return null;
}

/// Tells go_router to re-run [authRedirect] whenever the user signs in or
/// out (`GoRouter.refreshListenable`).
/// Owned by whoever owns the router (e.g. `_AheadAppState`): create it once
/// with the router and call [dispose] when the router is disposed.
class AuthStateListenable extends ChangeNotifier {
  AuthStateListenable(AuthRepository auth) {
    _subscription = auth.authStateChanges().listen((_) => notifyListeners());
  }

  late final StreamSubscription<AppUser?> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}
