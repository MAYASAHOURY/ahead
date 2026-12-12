import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../auth/auth_test_helpers.dart';

/// Sprint 01 architecture conventions for M3 (decisions 2 and 4).
void main() {
  Map<String, Object?> arb(String locale) =>
      jsonDecode(File('lib/core/l10n/app_$locale.arb').readAsStringSync())
          as Map<String, Object?>;

  test('every settings key exists in Hebrew and English, camelCase', () {
    bool isKey(String k) => RegExp(r'^settings[A-Z]\w*$').hasMatch(k);
    final heKeys = arb('he').keys.where(isKey).toSet();
    expect(heKeys, hasLength(greaterThan(25)));
    expect(arb('en').keys.where(isKey).toSet(), heKeys);
  });

  test('the Hebrew confirmation word is "מחק" (US-7)', () {
    expect(he.settingsDeleteWord, 'מחק');
    expect(
      he.settingsDeleteConfirmLabel(he.settingsDeleteWord),
      contains('מחק'),
    );
  });

  test('the delete screen never claims server-side deletion in demo mode', () {
    expect(he.settingsDeleteDemoBody, contains('אין שרת'));
  });

  test('spacing comes from design tokens, not literals', () {
    final literal = RegExp(r'SizedBox\((height|width): \d');
    final offenders = [
      for (final f in Directory('lib/features/settings').listSync())
        if (f is File && literal.hasMatch(f.readAsStringSync())) f.path,
    ];
    expect(offenders, isEmpty);
  });
}
