import 'package:ahead/domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../fakes/fakes.dart';

void main() {
  final noa = NoaScenario(DateTime(2026, 12, 15)).user;
  const testPassword = 'pw-for-tests';

  FakeAuthRepository repo({AppUser? google}) => FakeAuthRepository(
    accounts: {noa.email: (password: testPassword, user: noa)},
    googleUser: google,
  );

  group('FakeAuthRepository (FR-1)', () {
    test(
      'email sign-in: success emits the user; email is case-insensitive',
      () async {
        final auth = repo();
        final states = <AppUser?>[];
        final sub = auth.authStateChanges().listen(states.add);
        final result = await auth.signInWithEmail(
          email: 'NOA@example.com',
          password: testPassword,
        );
        await Future<void>.delayed(Duration.zero);
        expect(result, Ok(noa));
        expect(auth.currentUser, noa);
        expect(states, [null, noa]);
        await sub.cancel();
        await auth.dispose();
      },
    );

    test('wrong password → invalidCredentials, stays signed out', () async {
      final auth = repo();
      expect(
        await auth.signInWithEmail(email: noa.email, password: 'nope'),
        const Err<AppUser>(DomainError(DomainErrorKind.invalidCredentials)),
      );
      expect(auth.currentUser, isNull);
      await auth.dispose();
    });

    test('sign-up: new account works, existing email is rejected', () async {
      final auth = repo();
      expect(
        await auth.signUpWithEmail(
          name: 'נועה',
          email: noa.email,
          password: testPassword,
        ),
        const Err<AppUser>(DomainError(DomainErrorKind.emailAlreadyInUse)),
      );
      final created = await auth.signUpWithEmail(
        name: 'דן',
        email: 'dan@example.com',
        password: testPassword,
      );
      expect((created as Ok<AppUser>).value.email, 'dan@example.com');
      expect(auth.currentUser?.name, 'דן');
      await auth.dispose();
    });

    test(
      'Google: cancelled when the sheet is closed, success otherwise',
      () async {
        final cancelled = repo();
        expect(
          await cancelled.signInWithGoogle(),
          const Err<AppUser>(DomainError(DomainErrorKind.cancelled)),
        );
        await cancelled.dispose();

        final auth = repo(google: noa);
        expect(await auth.signInWithGoogle(), Ok(noa));
        await auth.dispose();
      },
    );

    test('sign-out clears the current user and emits null', () async {
      final auth = FakeAuthRepository(signedInAs: noa);
      final states = <AppUser?>[];
      final sub = auth.authStateChanges().listen(states.add);
      await auth.signOut();
      await Future<void>.delayed(Duration.zero);
      expect(auth.currentUser, isNull);
      expect(states, [noa, null]);
      await sub.cancel();
      await auth.dispose();
    });
  });
}
