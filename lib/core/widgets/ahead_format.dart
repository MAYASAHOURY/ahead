// Shared date and time formatting for every screen (PRD D1/D2 §6): 24-hour
// HH:MM, dd.MM dates, and every number or time inside a Hebrew sentence
// wrapped in a left-to-right isolate so it keeps its order.

/// Wraps [text] in Unicode LRI … PDI.
String ltrIsolate(String text) => '\u2066$text\u2069';

/// "07:15" (24-hour, zero-padded).
String formatTime24(DateTime value) =>
    '${value.hour.toString().padLeft(2, '0')}:'
    '${value.minute.toString().padLeft(2, '0')}';

/// "15.12" / "05.01" (dd.MM, zero-padded).
String formatShortDate(DateTime value) =>
    '${value.day.toString().padLeft(2, '0')}.'
    '${value.month.toString().padLeft(2, '0')}';

/// "17.12, 23:59" for a deadline, each part isolated left-to-right.
String formatDueDate(DateTime dueAt) =>
    '${ltrIsolate(formatShortDate(dueAt))}, ${ltrIsolate(formatTime24(dueAt))}';

/// Whole calendar days from [from] to [to] (0 = same day, 1 = next day,
/// negative = in the past).
int calendarDaysBetween(DateTime from, DateTime to) => DateTime(
  to.year,
  to.month,
  to.day,
).difference(DateTime(from.year, from.month, from.day)).inDays;
