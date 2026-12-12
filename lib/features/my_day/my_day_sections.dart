import 'package:flutter/material.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/my_day/my_day_format.dart';

/// The "ההרצאה הבאה" card (PRD D1 §3). One tap opens the summary (D3).
/// Screen readers hear the whole card as one sentence (NFR-8).
class NextLectureCard extends StatelessWidget {
  const NextLectureCard({
    required this.card,
    required this.today,
    required this.onTap,
    super.key,
  });

  final LectureCard card;
  final DateTime today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final lecture = card.lecture;
    final when = formatWhen(l10n, today, lecture.start);
    final line = l10n.myDayLectureLine(lecture.number, lecture.topic);
    final status = summaryStatusText(l10n, card.summaryStatus);
    final location = lecture.location;
    final semantics = [
      '${l10n.myDayNextLectureHeader}: ${card.courseName}',
      line,
      when,
      ?location,
      status,
      l10n.myDayOpenSummary,
    ].join('. ');
    return AheadCard(
      onTap: onTap,
      semanticLabel: semantics,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(card.courseName, style: theme.textTheme.titleLarge),
          SizedBox(height: tokens.spaceXs),
          Text(line, style: theme.textTheme.bodyLarge),
          SizedBox(height: tokens.spaceXs),
          Text(
            location == null ? when : '$when · $location',
            style: theme.textTheme.bodyMedium,
          ),
          SizedBox(height: tokens.spaceSm),
          Row(
            children: [
              Icon(
                card.summaryStatus == SummaryStatus.ready
                    ? Icons.menu_book
                    : Icons.hourglass_empty,
                size: 20,
                color: theme.colorScheme.primary,
              ),
              SizedBox(width: tokens.spaceXs),
              Expanded(
                child: Text(
                  status,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// One row of "הרצאות היום": time and course, then lecture and room.
class TodayLectureTile extends StatelessWidget {
  const TodayLectureTile({required this.card, required this.onTap, super.key});

  final LectureCard card;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lecture = card.lecture;
    final location = lecture.location;
    final line = l10n.myDayLectureLine(lecture.number, lecture.topic);
    return AheadListTile(
      leadingIcon: Icons.co_present_outlined,
      title: '${ltr(formatTime(lecture.start))} · ${card.courseName}',
      subtitle: location == null ? line : '$line · $location',
      onTap: onTap,
    );
  }
}

/// "אין היום הרצאות. המטלה הבאה: …" (PRD D1 §6, US-D1-2). [next] is the
/// nearest assignment not marked submitted; without one only the first
/// sentence is shown.
class NoLecturesMessage extends StatelessWidget {
  const NoLecturesMessage({required this.next, super.key});

  final AssignmentItem? next;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final next = this.next;
    final text = next == null
        ? l10n.myDayNoLecturesToday
        : '${l10n.myDayNoLecturesToday}. ${l10n.myDayNextAssignment(next.assignment.title, next.courseName, formatDue(next.assignment.dueAt))}';
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: tokens.spaceMd,
        vertical: tokens.spaceSm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.event_available, color: theme.colorScheme.primary),
          SizedBox(width: tokens.spaceSm),
          Expanded(child: Text(text, style: theme.textTheme.bodyLarge)),
        ],
      ),
    );
  }
}

/// One row of "להגשה השבוע": title, course, deadline and time left, the
/// "הוגשה" mark, and the moved-deadline tag (PRD D1 §3, §6).
class AssignmentTile extends StatelessWidget {
  const AssignmentTile({
    required this.item,
    required this.today,
    required this.onTap,
    super.key,
  });

  final AssignmentItem item;
  final DateTime today;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.tokens;
    final due = item.assignment.dueAt;
    final parts = [
      item.courseName,
      l10n.myDayDueOn(formatDue(due)),
      if (item.submitted)
        l10n.myDaySubmitted
      else
        l10n.myDayDaysLeft(daysFrom(today, due)),
    ];
    final previous = item.previousDueAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AheadListTile(
          leadingIcon: item.submitted
              ? Icons.check_circle_outline
              : Icons.assignment_outlined,
          title: item.assignment.title,
          subtitle: parts.join(' · '),
          onTap: onTap,
        ),
        if (item.deadlineChanged && previous != null)
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: tokens.spaceMd,
              end: tokens.spaceMd,
              bottom: tokens.spaceSm,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: DeadlineChangedTag(from: previous, to: due),
            ),
          ),
      ],
    );
  }
}

/// "מועד ההגשה השתנה: 12.12 ← 15.12".
class DeadlineChangedTag extends StatelessWidget {
  const DeadlineChangedTag({required this.from, required this.to, super.key});

  final DateTime from;
  final DateTime to;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final colors = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.tertiaryContainer,
        borderRadius: BorderRadius.circular(tokens.radiusSm),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: tokens.spaceSm,
          vertical: tokens.spaceXs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.event_repeat,
              size: 18,
              color: colors.onTertiaryContainer,
            ),
            SizedBox(width: tokens.spaceXs),
            Flexible(
              child: Text(
                AppLocalizations.of(context).myDayDeadlineChanged(
                  ltr(formatShortDate(from)),
                  ltr(formatShortDate(to)),
                ),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.onTertiaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "התראות כבויות" banner when the OS notification permission is off (US-6
/// error case).
class NotificationsOffBanner extends StatelessWidget {
  const NotificationsOffBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final colors = theme.colorScheme;
    return Semantics(
      container: true,
      label:
          '${l10n.myDayNotificationsOffTitle}. ${l10n.myDayNotificationsOffBody}',
      excludeSemantics: true,
      child: Material(
        color: colors.errorContainer,
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: tokens.spaceMd,
            vertical: tokens.spaceSm,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.notifications_off_outlined,
                color: colors.onErrorContainer,
              ),
              SizedBox(width: tokens.spaceSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.myDayNotificationsOffTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: colors.onErrorContainer,
                      ),
                    ),
                    Text(
                      l10n.myDayNotificationsOffBody,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onErrorContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
