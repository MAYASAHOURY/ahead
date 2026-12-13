import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/widgets/ahead_format.dart';
import 'package:ahead/domain/domain.dart';

// My Day-specific formatting (PRD D1 §6). Shared time/date rules live in
// lib/core/widgets/ahead_format.dart.

/// "היום, 10:00" / "מחר, 10:00" / "17.12, 10:00".
String formatWhen(AppLocalizations l10n, DateTime today, DateTime value) {
  final day = switch (calendarDaysBetween(today, value)) {
    0 => l10n.myDayToday,
    1 => l10n.myDayTomorrow,
    _ => ltrIsolate(formatShortDate(value)),
  };
  return l10n.myDayWhen(day, ltrIsolate(formatTime24(value)));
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
