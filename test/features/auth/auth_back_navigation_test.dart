import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:ahead/app/routes.dart';
import 'package:ahead/data/app_dependencies.dart';
import 'package:ahead/features/auth/auth_routes.dart';
import 'package:ahead/features/auth/sign_in_screen.dart';
import 'package:ahead/features/auth/sign_up_screen.dart';

import 'auth_test_helpers.dart';

/// Regression (Android preview, 11 Dec): Back on the sign-up screen closed the
/// app instead of returning to sign-in, because nothing was below sign-up.
void main() {
  Future<void> openSignUp(WidgetTester tester) async {
    final deps = AppDependencies.demo(latency: Duration.zero);
    await pumpRouterHe(
      tester,
      GoRouter(initialLocation: AppRoutes.signIn, routes: authRoutes(deps)),
    );
    await tapVisible(tester, find.text(he.authGoToSignUp));
    await tester.pumpAndSettle();
    expect(find.byType(SignUpScreen), findsOneWidget);
  }

  testWidgets('system Back on sign-up returns to sign-in', (tester) async {
    await openSignUp(tester);
    // False would mean "nothing to pop": Android then closes the app.
    expect(await tester.binding.handlePopRoute(), isTrue);
    await tester.pumpAndSettle();
    expect(find.byType(SignUpScreen), findsNothing);
    expect(find.byType(SignInScreen), findsOneWidget);
  });

  testWidgets('sign-up has a Back arrow that returns to sign-in', (
    tester,
  ) async {
    await openSignUp(tester);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(SignUpScreen), findsNothing);
    expect(find.byType(SignInScreen), findsOneWidget);
  });
}
