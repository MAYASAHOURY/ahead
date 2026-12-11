import 'package:flutter/material.dart';

import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/courses/courses_strings.dart';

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

/// Hebrew message for a Moodle/courses failure. Never shows internals.
String coursesErrorText(DomainErrorKind kind) => switch (kind) {
  DomainErrorKind.invalidMoodleToken => CoursesStrings.tokenInvalid,
  DomainErrorKind.network => CoursesStrings.errorNetwork,
  DomainErrorKind.serviceUnavailable => CoursesStrings.errorUnavailable,
  DomainErrorKind.notFound => CoursesStrings.courseNotFoundTitle,
  _ => CoursesStrings.errorUnknown,
};
