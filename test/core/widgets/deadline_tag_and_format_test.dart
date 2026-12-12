import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/widgets/widgets.dart';

import '../../helpers/pump_he.dart';

final AppLocalizations _he = lookupAppLocalizations(const Locale('he'));

void main() {
  testWidgets('deadline tag shows both dates, each isolated LTR', (
    tester,
  ) async {
    usePhoneView(tester);
    await pumpHe(
      tester,
      AheadDeadlineChangedTag(
        from: DateTime(2026, 12, 12, 23, 59),
        to: DateTime(2026, 12, 15, 23, 59),
      ),
    );
    expect(
      find.text(
        _he.deadlineChangedTag('\u206612.12\u2069', '\u206615.12\u2069'),
      ),
      findsOneWidget,
    );
    expect(_he.deadlineChangedTag('a', 'b'), 'מועד ההגשה השתנה: a ← b');
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  });

  test('shared formats: HH:MM, dd.MM, deadline, calendar days', () {
    expect(formatTime24(DateTime(2026, 12, 14, 7, 5)), '07:05');
    expect(formatShortDate(DateTime(2027, 1, 5)), '05.01');
    expect(
      formatDueDate(DateTime(2026, 12, 17, 23, 59)),
      '\u206617.12\u2069, \u206623:59\u2069',
    );
    final now = DateTime(2026, 12, 14, 8, 30);
    expect(calendarDaysBetween(now, DateTime(2026, 12, 14, 23, 59)), 0);
    expect(calendarDaysBetween(now, DateTime(2026, 12, 17)), 3);
    expect(calendarDaysBetween(now, DateTime(2026, 12, 11, 23, 59)), -3);
  });
}
