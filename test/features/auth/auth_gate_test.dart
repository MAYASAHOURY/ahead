import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/app/routes.dart';
import 'package:ahead/features/auth/auth_gate.dart';

void main() {
  group('authRedirect (PRD M1 US-M1-3)', () {
    test('signed out: every inner screen goes to sign-in', () {
      for (final location in [
        AppRoutes.myDay,
        AppRoutes.assignments,
        AppRoutes.settings,
        AppRoutes.course('course-ds'),
      ]) {
        expect(
          authRedirect(signedIn: false, location: location),
          AppRoutes.signIn,
          reason: location,
        );
      }
    });

    test('signed out: sign-in and sign-up stay', () {
      expect(authRedirect(signedIn: false, location: AppRoutes.signIn), isNull);
      expect(authRedirect(signedIn: false, location: signUpPath), isNull);
    });

    test('signed in: auth screens go to My Day, others stay', () {
      expect(
        authRedirect(signedIn: true, location: AppRoutes.signIn),
        AppRoutes.myDay,
      );
      expect(
        authRedirect(signedIn: true, location: signUpPath),
        AppRoutes.myDay,
      );
      expect(authRedirect(signedIn: true, location: AppRoutes.more), isNull);
    });
  });
}
