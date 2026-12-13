import 'package:flutter_test/flutter_test.dart';

import 'auth_test_helpers.dart';

import 'package:ahead/features/auth/auth_validators.dart';

void main() {
  group('AuthValidators (PRD M1 §6)', () {
    test('name: 2 to 50 characters after trimming', () {
      expect(AuthValidators.name(he, 'נועה'), isNull);
      expect(AuthValidators.name(he, '  נ  '), he.authNameInvalid);
      expect(AuthValidators.name(he, ''), he.authNameInvalid);
      expect(AuthValidators.name(he, null), he.authNameInvalid);
      expect(AuthValidators.name(he, 'א' * 50), isNull);
      expect(AuthValidators.name(he, 'א' * 51), he.authNameInvalid);
    });

    test('email: format, no spaces inside', () {
      expect(AuthValidators.email(he, 'noa@example.com'), isNull);
      expect(AuthValidators.email(he, '  noa@example.com  '), isNull);
      for (final bad in [
        '',
        'noa',
        'noa@',
        'noa@example',
        'no a@example.com',
      ]) {
        expect(AuthValidators.email(he, bad), he.authEmailInvalid, reason: bad);
      }
    });

    test('new password: 8+ characters with a letter and a digit', () {
      expect(AuthValidators.newPassword(he, 'Ahead2026x'), isNull);
      expect(AuthValidators.newPassword(he, 'סיסמה2026'), isNull);
      for (final bad in ['', 'Ab1', 'abcdefgh', '12345678']) {
        expect(AuthValidators.newPassword(he, bad), he.authPasswordWeak);
      }
    });

    test('sign-in password: only required, policy not revealed', () {
      expect(AuthValidators.existingPassword(he, 'x'), isNull);
      expect(AuthValidators.existingPassword(he, ''), he.authPasswordRequired);
    });

    test('confirm password must match', () {
      expect(
        AuthValidators.confirmPassword(he, 'Ahead2026x', 'Ahead2026x'),
        isNull,
      );
      expect(
        AuthValidators.confirmPassword(he, 'Ahead2026y', 'Ahead2026x'),
        he.authPasswordsDontMatch,
      );
    });

    test('emails are normalized', () {
      expect(
        AuthValidators.normalizeEmail(' Noa@Example.COM '),
        'noa@example.com',
      );
    });
  });
}
