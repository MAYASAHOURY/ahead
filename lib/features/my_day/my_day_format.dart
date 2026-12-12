import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/domain/domain.dart';

// Formatting rules for My Day (PRD D1 §6): 24-hour time, `dd.MM` dates, and
// every number or time inside a Hebrew sentence wrapped in a left-to-right
// isolate so it keeps its order.

/// Wraps [text] in Unicode LRI … PDI.
String ltr(String text) => '\u2066$text\u2069';

/// "10:00" (24-hour, zero-padded).
String formatTime(DateTime value) =>
    '${value.hour.toString().padLeft(2, '0')}:'
    '${value.minute.toString().padLeft(2, '0')}';

/// "15.12" / "05.01" (dd.MM, zero-padded), as in the PRD examples and the
/// demo notifications.
String formatShortDate(DateTime value) =>
    '${value.day.toString().padLeft(2, '0')}.'
    '${value.month.toString().padLeft(2, '0')}';

DateTime _dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

/// Whole calendar days from [today] to [value] (0 = today, 1 = tomorrow).
int daysFrom(DateTime today, DateTime value) =>
    _dateOnly(value).difference(_dateOnly(today)).inDays;

/// "היום, 10:00" / "מחר, 10:00" / "17.12, 10:00".
String formatWhen(AppLocalizations l10n, DateTime today, DateTime value) {
  final days = daysFrom(today, value);
  final day = switch (days) {
    0 => l10n.myDayToday,
    1 => l10n.myDayTomorrow,
    _ => ltr(formatShortDate(value)),
  };
  return l10n.myDayWhen(day, ltr(formatTime(value)));
}

/// Summary status as shown on a lecture card.
String summaryStatusText(AppLocalizations l10n, SummaryStatus status) =>
    switch (status) {
      SummaryStatus.ready => l10n.myDaySummaryReady,
      SummaryStatus.preparing => l10n.myDaySummaryPreparing,
      SummaryStatus.noMaterials => l10n.myDaySummaryNoMaterials,
      SummaryStatus.unavailable => l10n.myDaySummaryUnavailable,
      SummaryStatus.partial => l10n.myDaySummaryPartial,
    };

/// "15.12, 23:59" for a deadline.
String formatDue(DateTime dueAt) =>
    '${ltr(formatShortDate(dueAt))}, ${ltr(formatTime(dueAt))}';
