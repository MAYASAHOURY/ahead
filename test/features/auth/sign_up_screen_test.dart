import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/features/auth/auth_strings.dart';
import 'package:ahead/features/auth/sign_up_screen.dart';

import 'auth_test_helpers.dart';

void main() {
  group('SignUpScreen (FR-1, PRD M1 US-M1-1), Hebrew RTL', () {
    Future<void> fill(
      WidgetTester tester, {
      String name = 'דנה',
      String email = 'dana@example.com',
      String password = 'Ahead2026x',
      String? confirm,
    }) async {
      await enter(tester, AuthStrings.nameLabel, name);
      await enter(tester, AuthStrings.emailLabel, email);
      await enter(tester, AuthStrings.passwordLabel, password);
      await enter(
        tester,
        AuthStrings.confirmPasswordLabel,
        confirm ?? password,
      );
    }

    testWidgets('normal: a new account is created and signed in', (
      tester,
    ) async {
      final auth = fakeAuthWithNoa();
      await pumpScreenHe(tester, SignUpScreen(auth: auth, onGoToSignIn: () {}));
      await fill(tester, name: '  דנה  ', email: ' Dana@Example.com ');
      await tapVisible(tester, primaryButton(AuthStrings.signUpAction));
      await settle(tester);
      expect(auth.currentUser?.name, 'דנה');
      expect(auth.currentUser?.email, 'dana@example.com');
    });

    testWidgets('error: email already in use keeps the form filled', (
      tester,
    ) async {
      final auth = fakeAuthWithNoa();
      await pumpScreenHe(tester, SignUpScreen(auth: auth, onGoToSignIn: () {}));
      await fill(tester, email: testEmail);
      await tapVisible(tester, primaryButton(AuthStrings.signUpAction));
      await settle(tester);
      expect(auth.currentUser, isNull);
      expect(find.text(AuthStrings.errorEmailInUse), findsOneWidget);
      expect(find.text(testEmail), findsOneWidget);
    });

    testWidgets('edge: each invalid field gets its own message', (
      tester,
    ) async {
      final auth = fakeAuthWithNoa();
      await pumpScreenHe(tester, SignUpScreen(auth: auth, onGoToSignIn: () {}));
      await fill(
        tester,
        name: 'ד',
        email: 'not-an-email',
        password: 'short',
        confirm: 'different',
      );
      await tapVisible(tester, primaryButton(AuthStrings.signUpAction));
      await settle(tester);
      expect(find.text(AuthStrings.nameInvalid), findsOneWidget);
      expect(find.text(AuthStrings.emailInvalid), findsOneWidget);
      expect(find.text(AuthStrings.passwordWeak), findsOneWidget);
      expect(find.text(AuthStrings.passwordsDontMatch), findsOneWidget);
      expect(auth.currentUser, isNull);
    });

    testWidgets('link opens sign-in', (tester) async {
      var opened = false;
      await pumpScreenHe(
        tester,
        SignUpScreen(
          auth: fakeAuthWithNoa(),
          onGoToSignIn: () => opened = true,
        ),
      );
      await tapVisible(tester, find.text(AuthStrings.goToSignIn));
      expect(opened, isTrue);
    });

    testWidgets('accessibility: tap targets, labels, contrast (NFR-8)', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpScreenHe(
        tester,
        SignUpScreen(auth: fakeAuthWithNoa(), onGoToSignIn: () {}),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });

    testWidgets('200% text: no overflow (NFR-8)', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpScreenHe(
        tester,
        SignUpScreen(auth: fakeAuthWithNoa(), onGoToSignIn: () {}),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
