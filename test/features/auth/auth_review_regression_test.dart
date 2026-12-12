import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/features/auth/auth_gate.dart';

import 'auth_test_helpers.dart';

/// Regression tests for Dina's review on PR #34.
void main() {
  group('AuthStateListenable lifecycle (review point 3)', () {
    test('notifies on sign-in and sign-out', () async {
      final auth = fakeAuthWithNoa();
      final gate = AuthStateListenable(auth);
      var calls = 0;
      gate.addListener(() => calls++);

      await auth.signInWithEmail(email: testEmail, password: testPassword);
      await pumpEventQueue();
      final afterSignIn = calls;
      expect(afterSignIn, greaterThan(0));

      await auth.signOut();
      await pumpEventQueue();
      expect(calls, greaterThan(afterSignIn));
      gate.dispose();
    });

    test(
      'after dispose it stops listening (no notify on a dead notifier)',
      () async {
        final auth = fakeAuthWithNoa();
        final gate = AuthStateListenable(auth)..dispose();
        // A live subscription would call notifyListeners() on the disposed
        // notifier here, which throws in debug mode.
        await auth.signInWithEmail(email: testEmail, password: testPassword);
        await pumpEventQueue();
        await auth.signOut();
        await pumpEventQueue();
        expect(gate, isA<AuthStateListenable>());
      },
    );
  });

  group('Strings in ARB (review point 1)', () {
    Map<String, Object?> arb(String locale) =>
        jsonDecode(File('lib/core/l10n/app_$locale.arb').readAsStringSync())
            as Map<String, Object?>;

    test('every auth key exists in Hebrew and English, camelCase', () {
      bool isAuthKey(String k) => RegExp(r'^auth[A-Z]\w*$').hasMatch(k);
      final heKeys = arb('he').keys.where(isAuthKey).toSet();
      final enKeys = arb('en').keys.where(isAuthKey).toSet();
      expect(heKeys, isNotEmpty);
      expect(enKeys, heKeys);
      expect(arb('he').keys.where((k) => k.startsWith('auth_')), isEmpty);
      for (final k in enKeys) {
        expect((arb('en')[k]! as String).trim(), isNotEmpty, reason: k);
      }
    });

    test('no Dart string-constant class left in the feature', () {
      expect(File('lib/features/auth/auth_strings.dart').existsSync(), isFalse);
    });
  });

  test('Hebrew is gender-neutral (review point 2)', () {
    expect(he.authWelcome, 'ברוכים הבאים ל-ahead');
    expect(he.authSigningIn, 'מתבצעת כניסה…');
    expect(he.authSigningUp, 'יוצרים חשבון…');
    final all = [he.authWelcome, he.authSigningIn, he.authSigningUp];
    for (final feminineOnly in ['ברוכה', 'נכנסת', 'יוצרת']) {
      expect(all.any((s) => s.contains(feminineOnly)), isFalse);
    }
  });

  test('spacing comes from design tokens, not literals (review point 4)', () {
    final literal = RegExp(r'SizedBox\((height|width): \d');
    final offenders = [
      for (final f in Directory('lib/features/auth').listSync(recursive: true))
        if (f is File &&
            f.path.endsWith('.dart') &&
            literal.hasMatch(f.readAsStringSync()))
          f.path,
    ];
    expect(offenders, isEmpty);
  });
}
