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
    final palette = context.palette;
    return AheadCard(
      onTap: onTap,
      semanticLabel: semantics,
      tone: AheadTone.blush,
      padding: EdgeInsetsDirectional.all(tokens.spaceLg - 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  location == null ? when : '$when · $location',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: palette.onBlush,
                  ),
                ),
              ),
              SizedBox(width: tokens.spaceSm),
              // Decorative "open" affordance; the whole card is the button.
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: palette.ink,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward,
                  size: 18,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: tokens.spaceSm),
          Text(
            card.courseName,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
              fontVariations: const [FontVariation.weight(800)],
            ),
          ),
          SizedBox(height: tokens.spaceXs),
          Text(line, style: theme.textTheme.bodyLarge),
          SizedBox(height: tokens.spaceMd),
          AheadPill(
            label: status,
            icon: card.summaryStatus == SummaryStatus.ready
                ? Icons.auto_stories_outlined
                : Icons.hourglass_empty,
            emphasized: card.summaryStatus == SummaryStatus.ready,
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
      tone: AheadTone.blush,
      title: '${ltrIsolate(formatTime24(lecture.start))} · ${card.courseName}',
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
        : '${l10n.myDayNoLecturesToday}. ${l10n.myDayNextAssignment(next.assignment.title, next.courseName, formatDueDate(next.assignment.dueAt))}';
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: tokens.spaceMd,
        vertical: tokens.spaceXs,
      ),
      child: AheadCard(
        tone: AheadTone.sage,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AheadEmoji('🌿', size: 26),
            SizedBox(width: tokens.spaceMd),
            Expanded(child: Text(text, style: theme.textTheme.bodyLarge)),
          ],
        ),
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
      l10n.myDayDueOn(formatDueDate(due)),
      if (item.submitted)
        l10n.myDaySubmitted
      else
        l10n.myDayDaysLeft(calendarDaysBetween(today, due)),
    ];
    final previous = item.previousDueAt;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AheadListTile(
          leadingIcon: item.submitted
              ? Icons.check_circle_outline
              : Icons.assignment_outlined,
          tone: item.submitted ? AheadTone.sage : AheadTone.butter,
          title: item.assignment.title,
          subtitle: parts.join(' · '),
          onTap: onTap,
        ),
        if (item.deadlineChanged && previous != null)
          Padding(
            padding: EdgeInsetsDirectional.only(
              start: tokens.spaceMd + 54,
              end: tokens.spaceMd,
              bottom: tokens.spaceMd,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: AheadDeadlineChangedTag(from: previous, to: due),
            ),
          ),
      ],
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
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          tokens.spaceMd,
          tokens.spaceSm,
          tokens.spaceMd,
          0,
        ),
        child: Material(
          color: colors.errorContainer,
          borderRadius: BorderRadius.circular(tokens.radiusMd),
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
      ),
    );
  }
}
