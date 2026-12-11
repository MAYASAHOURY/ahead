import 'package:flutter/material.dart';

import 'package:ahead/domain/domain.dart';
import 'package:ahead/core/l10n/generated/app_localizations.dart';

/// "יום ה׳, 17 בדצמ׳ 2026 · 10:00" style date-time from Material's localized
/// formats (24-hour time, he locale).
String formatDateTime(BuildContext context, DateTime value) {
  final l = MaterialLocalizations.of(context);
  final time = l.formatTimeOfDay(
    TimeOfDay.fromDateTime(value),
    alwaysUse24HourFormat: true,
  );
  return '${l.formatMediumDate(value)} · $time';
}

String formatDate(BuildContext context, DateTime value) =>
    MaterialLocalizations.of(context).formatMediumDate(value);

/// Localized message for a Moodle/courses failure. Never shows internals.
String coursesErrorText(AppLocalizations l10n, DomainErrorKind kind) =>
    switch (kind) {
      DomainErrorKind.invalidMoodleToken => l10n.coursesTokenInvalid,
      DomainErrorKind.network => l10n.coursesErrorNetwork,
      DomainErrorKind.serviceUnavailable => l10n.coursesErrorUnavailable,
      DomainErrorKind.notFound => l10n.coursesCourseNotFoundTitle,
      _ => l10n.coursesErrorUnknown,
    };
