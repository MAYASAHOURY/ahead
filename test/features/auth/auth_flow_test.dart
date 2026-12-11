import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/app/app.dart';
import 'package:ahead/data/app_dependencies.dart';
import 'package:ahead/features/auth/auth_strings.dart';

import 'auth_test_helpers.dart';

/// The integrated app (shell + M1 + demo data): PRD M1 US-M1-1…3 end to end.
void main() {
  testWidgets('sign up → My Day → sign out → sign in again', (tester) async {
    final deps = AppDependencies.demo(latency: Duration.zero);
    await tester.pumpWidget(AheadApp(dependencies: deps));
    await tester.pumpAndSettle();

    // Signed out: the app opens on sign-in, not My Day.
    expect(find.text(AuthStrings.welcome), findsOneWidget);
    expect(find.text('היום שלי'), findsNothing);

    await tapVisible(tester, find.text(AuthStrings.goToSignUp));
    await tester.pumpAndSettle();
    await enter(tester, AuthStrings.nameLabel, 'נועה');
    await enter(tester, AuthStrings.emailLabel, testEmail);
    await enter(tester, AuthStrings.passwordLabel, testPassword);
    await enter(tester, AuthStrings.confirmPasswordLabel, testPassword);
    await tapVisible(tester, primaryButton(AuthStrings.signUpAction));
    await tester.pumpAndSettle();

    // Signed in: My Day is home.
    expect(deps.auth.currentUser?.email, testEmail);
    expect(find.text('היום שלי'), findsWidgets);

    // Sign out from the More tab.
    await tester.tap(find.text('עוד').last);
    await tester.pumpAndSettle();
    await tapVisible(tester, find.text(AuthStrings.signOut));
    await tester.pumpAndSettle();
    expect(deps.auth.currentUser, isNull);
    expect(find.text(AuthStrings.welcome), findsOneWidget);

    // Sign in again with the same (in-memory) account.
    await enter(tester, AuthStrings.emailLabel, testEmail);
    await enter(tester, AuthStrings.passwordLabel, testPassword);
    await tapVisible(tester, primaryButton(AuthStrings.signInAction));
    await tester.pumpAndSettle();
    expect(find.text('היום שלי'), findsWidgets);
  });
}
