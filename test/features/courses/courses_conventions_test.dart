import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../auth/auth_test_helpers.dart';

/// Sprint 01 architecture conventions for M2 (decisions 2 and 4, Dina's
/// review rules on #34 applied to M2 as well).
void main() {
  Map<String, Object?> arb(String locale) =>
      jsonDecode(File('lib/core/l10n/app_$locale.arb').readAsStringSync())
          as Map<String, Object?>;

  test('every courses key exists in Hebrew and English, camelCase', () {
    bool isKey(String k) => RegExp(r'^courses[A-Z]\w*$').hasMatch(k);
    final heKeys = arb('he').keys.where(isKey).toSet();
    final enKeys = arb('en').keys.where(isKey).toSet();
    expect(heKeys, hasLength(greaterThan(30)));
    expect(enKeys, heKeys);
    expect(
      File('lib/features/courses/courses_strings.dart').existsSync(),
      isFalse,
    );
  });

  test('no bidi control characters inside ARB values (passed as args)', () {
    for (final locale in ['he', 'en']) {
      final raw = File('lib/core/l10n/app_$locale.arb').readAsStringSync();
      expect(raw.contains('\u2066') || raw.contains('\u2069'), isFalse);
    }
  });

  test('Hebrew progress labels are gender-neutral', () {
    expect(he.coursesCheckingToken, 'בודקים את הטוקן…');
    expect(he.coursesImporting, 'מייבאים…');
  });

  test('demo tokens are shown isolated as LTR inside the Hebrew text', () {
    final text = he.coursesDemoBody(
      '\u2066noa-ok\u2069',
      '\u2066noa-empty\u2069',
    );
    expect(text, contains('\u2066noa-ok\u2069'));
    expect(text, contains('\u2066noa-empty\u2069'));
  });

  test('spacing comes from design tokens, not literals', () {
    final literal = RegExp(r'SizedBox\((height|width): \d');
    final offenders = [
      for (final f in Directory('lib/features/courses').listSync())
        if (f is File && literal.hasMatch(f.readAsStringSync())) f.path,
    ];
    expect(offenders, isEmpty);
  });
}
