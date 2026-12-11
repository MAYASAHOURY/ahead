import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:ahead/data/app_dependencies.dart';
import 'package:ahead/features/auth/auth_gate.dart';
import 'package:ahead/features/auth/auth_routes.dart';
import 'package:ahead/features/auth/sign_out_tile.dart';

import 'auth_test_helpers.dart';

const _home = 'בית (בדיקה)';

/// M1 end to end through its exported routes and gate, wired the way the
/// central router does it (see authRoutes' docs). PRD M1 US-M1-1…3.
GoRouter _testRouter(AppDependencies deps, AuthStateListenable gate) =>
    GoRouter(
      refreshListenable: gate,
      redirect: (context, state) => authRedirect(
        signedIn: deps.auth.currentUser != null,
        location: state.matchedLocation,
      ),
      routes: [
        ...authRoutes(deps),
        GoRoute(
          path: '/',
          builder: (context, state) => Scaffold(
            body: ListView(
              children: [
                const Text(_home),
                SignOutTile(auth: deps.auth),
              ],
            ),
          ),
        ),
      ],
    );

void main() {
  testWidgets('sign up → home → sign out → sign in again', (tester) async {
    final deps = AppDependencies.demo(latency: Duration.zero);
    final gate = AuthStateListenable(deps.auth);
    addTearDown(gate.dispose);
    await pumpRouterHe(tester, _testRouter(deps, gate));

    // Signed out: only sign-in is reachable.
    expect(find.text(he.authWelcome), findsOneWidget);
    expect(find.text(_home), findsNothing);

    await tapVisible(tester, find.text(he.authGoToSignUp));
    await tester.pumpAndSettle();
    await enter(tester, he.authNameLabel, 'נועה');
    await enter(tester, he.authEmailLabel, testEmail);
    await enter(tester, he.authPasswordLabel, testPassword);
    await enter(tester, he.authConfirmPasswordLabel, testPassword);
    await tapVisible(tester, primaryButton(he.authSignUpAction));
    await tester.pumpAndSettle();
    expect(deps.auth.currentUser?.email, testEmail);
    expect(find.text(_home), findsOneWidget);

    await tapVisible(tester, find.text(he.authSignOut));
    await tester.pumpAndSettle();
    expect(deps.auth.currentUser, isNull);
    expect(find.text(he.authWelcome), findsOneWidget);

    await enter(tester, he.authEmailLabel, testEmail);
    await enter(tester, he.authPasswordLabel, testPassword);
    await tapVisible(tester, primaryButton(he.authSignInAction));
    await tester.pumpAndSettle();
    expect(find.text(_home), findsOneWidget);
  });
}
