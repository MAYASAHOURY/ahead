import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:ahead/app/routes.dart';
import 'package:ahead/data/app_dependencies.dart';
import 'package:ahead/features/auth/auth_gate.dart';
import 'package:ahead/features/auth/auth_routes.dart';
import 'package:ahead/features/courses/courses_routes.dart';
import 'package:ahead/features/settings/settings_routes.dart';

import '../auth/auth_test_helpers.dart';

/// M1 + M2 + M3 through their exported routes, wired like the central
/// router: sign up → connect Moodle → settings → switch off → delete all
/// data → back to sign-in, and the old account can't sign in.
void main() {
  testWidgets('M3 end to end in the demo data', (tester) async {
    final deps = AppDependencies.demo(latency: Duration.zero);
    final gate = AuthStateListenable(deps.auth);
    addTearDown(gate.dispose);
    final router = GoRouter(
      initialLocation: AppRoutes.settings,
      refreshListenable: gate,
      redirect: (context, state) => authRedirect(
        signedIn: deps.auth.currentUser != null,
        location: state.matchedLocation,
      ),
      routes: [
        ...authRoutes(deps),
        GoRoute(path: '/', redirect: (_, _) => AppRoutes.settings),
        ...coursesRoutes(deps),
        GoRoute(
          path: AppRoutes.more,
          builder: (context, state) => const Scaffold(),
          routes: settingsRoutes(deps),
        ),
      ],
    );
    await pumpRouterHe(tester, router);

    await tapVisible(tester, find.text(he.authGoToSignUp));
    await tester.pumpAndSettle();
    await enter(tester, he.authNameLabel, 'נועה');
    await enter(tester, he.authEmailLabel, testEmail);
    await enter(tester, he.authPasswordLabel, testPassword);
    await enter(tester, he.authConfirmPasswordLabel, testPassword);
    await tapVisible(tester, primaryButton(he.authSignUpAction));
    await tester.pumpAndSettle();
    expect(find.text(he.settingsTitle), findsOneWidget);

    // Settings → connect Moodle (M2) → back to settings.
    await tapVisible(tester, find.text(he.settingsConnectMoodle));
    await tester.pumpAndSettle();
    await enter(tester, he.coursesTokenLabel, 'noa-ok');
    await tapVisible(tester, primaryButton(he.coursesCheckToken));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('מבני נתונים'));
    await tapVisible(tester, primaryButton(he.coursesImportAction));
    await tester.pumpAndSettle();
    router.go(AppRoutes.settings);
    await tester.pumpAndSettle();
    expect(find.textContaining('מחובר ·'), findsOneWidget);

    // Switch a type off.
    await tapVisible(tester, find.text(he.settingsNotifySummaryReady));
    await tester.pumpAndSettle();
    expect(deps.auth.currentUser!.settings.notifySummaryReady, isFalse);

    // Delete all data with the typed word.
    await tapVisible(tester, find.text(he.settingsDeleteAll));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), he.settingsDeleteWord);
    await tester.pump();
    await tapVisible(tester, find.text(he.settingsDeleteAction));
    await tester.pumpAndSettle();

    expect(deps.auth.currentUser, isNull);
    expect(find.text(he.authWelcome), findsOneWidget);
    await enter(tester, he.authEmailLabel, testEmail);
    await enter(tester, he.authPasswordLabel, testPassword);
    await tapVisible(tester, primaryButton(he.authSignInAction));
    await tester.pumpAndSettle();
    expect(find.text(he.authErrorInvalidCredentials), findsOneWidget);
  });
}
