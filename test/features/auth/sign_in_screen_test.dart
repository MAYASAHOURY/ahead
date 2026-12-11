import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/auth/auth_strings.dart';
import 'package:ahead/features/auth/sign_in_screen.dart';

import '../../fakes/fakes.dart';
import 'auth_test_helpers.dart';

void main() {
  group('SignInScreen (FR-1, PRD M1 US-M1-2), Hebrew RTL', () {
    testWidgets('renders right-to-left with the demo-mode notice', (
      tester,
    ) async {
      await pumpScreenHe(
        tester,
        SignInScreen(auth: fakeAuthWithNoa(), onGoToSignUp: () {}),
      );
      expect(
        Directionality.of(tester.element(find.text(AuthStrings.welcome))),
        TextDirection.rtl,
      );
      expect(find.text(AuthStrings.demoModeTitle), findsOneWidget);
      // Email and password are typed left-to-right inside the Hebrew UI.
      final email = tester.widget<TextField>(
        find.descendant(
          of: field(AuthStrings.emailLabel),
          matching: find.byType(TextField),
        ),
      );
      expect(email.textDirection, TextDirection.ltr);
    });

    testWidgets('normal: correct details sign the student in', (tester) async {
      final auth = fakeAuthWithNoa();
      await pumpScreenHe(tester, SignInScreen(auth: auth, onGoToSignUp: () {}));
      await enter(tester, AuthStrings.emailLabel, '  Noa@Example.com ');
      await enter(tester, AuthStrings.passwordLabel, testPassword);
      await tapVisible(tester, primaryButton(AuthStrings.signInAction));
      await settle(tester);
      expect(auth.currentUser, testUser);
      expect(find.text(AuthStrings.errorInvalidCredentials), findsNothing);
    });

    testWidgets('error: wrong password shows one generic message', (
      tester,
    ) async {
      final auth = fakeAuthWithNoa();
      await pumpScreenHe(tester, SignInScreen(auth: auth, onGoToSignUp: () {}));
      await enter(tester, AuthStrings.emailLabel, testEmail);
      await enter(tester, AuthStrings.passwordLabel, 'Wrong2026x');
      await tapVisible(tester, primaryButton(AuthStrings.signInAction));
      await settle(tester);
      expect(auth.currentUser, isNull);
      expect(find.text(AuthStrings.errorInvalidCredentials), findsOneWidget);

      // Unknown email: exactly the same message (accounts aren't revealed).
      await enter(tester, AuthStrings.emailLabel, 'other@example.com');
      await tapVisible(tester, primaryButton(AuthStrings.signInAction));
      await settle(tester);
      expect(find.text(AuthStrings.errorInvalidCredentials), findsOneWidget);
    });

    testWidgets('edge: invalid input is caught before any request', (
      tester,
    ) async {
      final auth = fakeAuthWithNoa();
      await pumpScreenHe(tester, SignInScreen(auth: auth, onGoToSignUp: () {}));
      await tapVisible(tester, primaryButton(AuthStrings.signInAction));
      await settle(tester);
      expect(find.text(AuthStrings.emailInvalid), findsOneWidget);
      expect(find.text(AuthStrings.passwordRequired), findsOneWidget);
      expect(auth.currentUser, isNull);
    });

    testWidgets('edge: no connection shows the network message', (
      tester,
    ) async {
      await pumpScreenHe(
        tester,
        SignInScreen(auth: _OfflineAuth(), onGoToSignUp: () {}),
      );
      await enter(tester, AuthStrings.emailLabel, testEmail);
      await enter(tester, AuthStrings.passwordLabel, testPassword);
      await tapVisible(tester, primaryButton(AuthStrings.signInAction));
      await settle(tester);
      expect(find.text(AuthStrings.errorNetwork), findsOneWidget);
    });

    testWidgets('edge: double tap sends one request; button shows progress', (
      tester,
    ) async {
      final auth = _CountingAuth();
      await pumpScreenHe(tester, SignInScreen(auth: auth, onGoToSignUp: () {}));
      await enter(tester, AuthStrings.emailLabel, testEmail);
      await enter(tester, AuthStrings.passwordLabel, testPassword);
      await tapVisible(tester, primaryButton(AuthStrings.signInAction));
      await settle(tester);
      expect(primaryButton(AuthStrings.signingIn), findsOneWidget);
      expect(find.byType(LinearProgressIndicator), findsOneWidget);
      await tester.tap(
        primaryButton(AuthStrings.signingIn),
        warnIfMissed: false,
      );
      await tester.pump(const Duration(milliseconds: 600));
      expect(auth.signInCalls, 1);
    });

    testWidgets('password is hidden until the labelled toggle is used', (
      tester,
    ) async {
      await pumpScreenHe(
        tester,
        SignInScreen(auth: fakeAuthWithNoa(), onGoToSignUp: () {}),
      );
      TextField passwordField() => tester.widget<TextField>(
        find.descendant(
          of: field(AuthStrings.passwordLabel),
          matching: find.byType(TextField),
        ),
      );
      expect(passwordField().obscureText, isTrue);
      await tester.tap(find.byTooltip(AuthStrings.showPassword));
      await tester.pump();
      expect(passwordField().obscureText, isFalse);
      expect(find.byTooltip(AuthStrings.hidePassword), findsOneWidget);
    });

    testWidgets('link opens sign-up', (tester) async {
      var opened = false;
      await pumpScreenHe(
        tester,
        SignInScreen(
          auth: fakeAuthWithNoa(),
          onGoToSignUp: () => opened = true,
        ),
      );
      await tapVisible(tester, find.text(AuthStrings.goToSignUp));
      expect(opened, isTrue);
    });

    testWidgets('accessibility: tap targets, labels, contrast (NFR-8)', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpScreenHe(
        tester,
        SignInScreen(auth: fakeAuthWithNoa(), onGoToSignUp: () {}),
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
        SignInScreen(auth: fakeAuthWithNoa(), onGoToSignUp: () {}),
      );
      expect(tester.takeException(), isNull);
    });
  });
}

class _OfflineAuth extends FakeAuthRepository {
  @override
  Future<Result<AppUser>> signInWithEmail({
    required String email,
    required String password,
  }) async => const Err(DomainError(DomainErrorKind.network));
}

class _CountingAuth extends FakeAuthRepository {
  int signInCalls = 0;

  @override
  Future<Result<AppUser>> signInWithEmail({
    required String email,
    required String password,
  }) async {
    signInCalls++;
    await Future<void>.delayed(const Duration(milliseconds: 500));
    return const Err(DomainError(DomainErrorKind.invalidCredentials));
  }
}
