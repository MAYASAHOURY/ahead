import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:ahead/app/routes.dart';
import 'package:ahead/data/app_dependencies.dart';
import 'package:ahead/features/auth/auth_gate.dart';
import 'package:ahead/features/auth/auth_routes.dart';
import 'package:ahead/features/courses/courses_routes.dart';

import '../auth/auth_test_helpers.dart';

/// M1 + M2 through their exported routes, wired like the central router:
/// sign up → my courses → connect Moodle → import → course page.
void main() {
  testWidgets('M2 end to end in the demo data', (tester) async {
    final deps = AppDependencies.demo(latency: Duration.zero);
    final gate = AuthStateListenable(deps.auth);
    addTearDown(gate.dispose);
    final router = GoRouter(
      initialLocation: AppRoutes.courses,
      refreshListenable: gate,
      redirect: (context, state) => authRedirect(
        signedIn: deps.auth.currentUser != null,
        location: state.matchedLocation,
      ),
      routes: [
        ...authRoutes(deps),
        GoRoute(path: '/', redirect: (_, _) => AppRoutes.courses),
        ...coursesRoutes(deps),
        // Stands in for D3's route, which needs AppScope.
        GoRoute(
          path: '${AppRoutes.summary}/:lectureId',
          builder: (context, state) => Scaffold(
            body: Text('summary of ${state.pathParameters['lectureId']}'),
          ),
        ),
      ],
    );
    await pumpRouterHe(tester, router);

    // Signed out: the gate sends the student to sign-in first.
    await tapVisible(tester, find.text(he.authGoToSignUp));
    await tester.pumpAndSettle();
    await enter(tester, he.authNameLabel, 'נועה');
    await enter(tester, he.authEmailLabel, testEmail);
    await enter(tester, he.authPasswordLabel, testPassword);
    await enter(tester, he.authConfirmPasswordLabel, testPassword);
    await tapVisible(tester, primaryButton(he.authSignUpAction));
    await tester.pumpAndSettle();

    expect(find.text(he.coursesNotConnectedTitle), findsOneWidget);
    await tapVisible(tester, find.text(he.coursesConnectAction));
    await tester.pumpAndSettle();
    await enter(tester, he.coursesTokenLabel, 'noa-ok');
    await tapVisible(tester, primaryButton(he.coursesCheckToken));
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text('מבני נתונים'));
    await tapVisible(tester, find.text('מערכות הפעלה'));
    await tapVisible(tester, primaryButton(he.coursesImportAction));
    await tester.pumpAndSettle();

    expect(find.text(he.coursesMyCoursesTitle), findsOneWidget);
    await tapVisible(tester, find.text('מבני נתונים'));
    await tester.pumpAndSettle();
    expect(find.text(he.coursesLectureTitle(6, 'רקורסיה')), findsOneWidget);
    expect(find.text('מטלה 2'), findsOneWidget);

    // A lecture opens its summary (D3); Back returns to the course page.
    await tapVisible(tester, find.text(he.coursesLectureTitle(6, 'רקורסיה')));
    await tester.pumpAndSettle();
    expect(find.text('summary of lecture-ds-6'), findsOneWidget);
    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.text('מטלה 2'), findsOneWidget);
  });
}
