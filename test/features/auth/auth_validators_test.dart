import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/features/auth/auth_strings.dart';
import 'package:ahead/features/auth/auth_validators.dart';

void main() {
  group('AuthValidators (PRD M1 §6)', () {
    test('name: 2 to 50 characters after trimming', () {
      expect(AuthValidators.name('נועה'), isNull);
      expect(AuthValidators.name('  נ  '), AuthStrings.nameInvalid);
      expect(AuthValidators.name(''), AuthStrings.nameInvalid);
      expect(AuthValidators.name(null), AuthStrings.nameInvalid);
      expect(AuthValidators.name('א' * 50), isNull);
      expect(AuthValidators.name('א' * 51), AuthStrings.nameInvalid);
    });

    test('email: format, no spaces inside', () {
      expect(AuthValidators.email('noa@example.com'), isNull);
      expect(AuthValidators.email('  noa@example.com  '), isNull);
      for (final bad in [
        '',
        'noa',
        'noa@',
        'noa@example',
        'no a@example.com',
      ]) {
        expect(
          AuthValidators.email(bad),
          AuthStrings.emailInvalid,
          reason: bad,
        );
      }
    });

    test('new password: 8+ characters with a letter and a digit', () {
      expect(AuthValidators.newPassword('Ahead2026x'), isNull);
      expect(AuthValidators.newPassword('סיסמה2026'), isNull);
      for (final bad in ['', 'Ab1', 'abcdefgh', '12345678']) {
        expect(AuthValidators.newPassword(bad), AuthStrings.passwordWeak);
      }
    });

    test('sign-in password: only required, policy not revealed', () {
      expect(AuthValidators.existingPassword('x'), isNull);
      expect(AuthValidators.existingPassword(''), AuthStrings.passwordRequired);
    });

    test('confirm password must match', () {
      expect(
        AuthValidators.confirmPassword('Ahead2026x', 'Ahead2026x'),
        isNull,
      );
      expect(
        AuthValidators.confirmPassword('Ahead2026y', 'Ahead2026x'),
        AuthStrings.passwordsDontMatch,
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
