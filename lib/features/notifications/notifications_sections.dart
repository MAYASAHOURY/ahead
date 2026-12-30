import 'package:flutter/material.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/practice/practice_sections.dart'
    show contentDirection, isolateLtrRuns;

/// The title of a notification, built from its type (the contract's `text`
/// is only a detail line from the data).
String notificationTitle(AppLocalizations l10n, NotificationType type) =>
    switch (type) {
      NotificationType.assignmentDue => l10n.notificationsTitleAssignmentDue,
      NotificationType.moodleChange => l10n.notificationsTitleMoodleChange,
      NotificationType.summaryReady => l10n.notificationsTitleSummaryReady,
      NotificationType.explanationReady =>
        l10n.notificationsTitleExplanationReady,
    };

/// The icon of each type: deadlines, Moodle, summaries and explanations.
IconData notificationIcon(NotificationType type) => switch (type) {
  NotificationType.assignmentDue => AheadIcons.time,
  NotificationType.moodleChange => AheadIcons.deadlineMoved,
  NotificationType.summaryReady => AheadIcons.material,
  NotificationType.explanationReady => AheadIcons.summaryReady,
};

/// The tone of each type, as on the other screens: assignments are butter,
/// Moodle is powder, summaries and explanations (AI) are lilac.
AheadTone notificationTone(NotificationType type) => switch (type) {
  NotificationType.assignmentDue => AheadTone.butter,
  NotificationType.moodleChange => AheadTone.powder,
  NotificationType.summaryReady ||
  NotificationType.explanationReady => AheadTone.lilac,
};

/// The detail line as shown: Latin runs and dates are isolated left to
/// right, and a change such as "12.12 ← 15.12" stays on one line, so the old
/// and the new date are never split. Only the display changes.
String notificationDetail(String text) => isolateLtrRuns(
  text.replaceAllMapped(_change, (m) => '\u00A0${m[1]}\u00A0'),
);

/// An arrow between two values ("old ← new"), with a space on each side.
final RegExp _change = RegExp(' ([\u2190\u2192]) ');

/// When a notification arrived, relative to [now]: "עכשיו", "לפני 5 דקות",
/// "לפני שעתיים", "אתמול, 10:18", "לפני 3 ימים", and the date after a week.
/// A time in the future (a clock that is behind) counts as "עכשיו".
String notificationTime(AppLocalizations l10n, DateTime at, DateTime now) {
  final passed = now.difference(at);
  if (passed.inMinutes < 1) return l10n.notificationsTimeNow;
  if (passed.inMinutes < 60) {
    return l10n.notificationsTimeMinutes(passed.inMinutes);
  }
  final days = calendarDaysBetween(at, now);
  if (days <= 0) return l10n.notificationsTimeHours(passed.inHours);
  if (days == 1) {
    return l10n.notificationsTimeYesterday(ltrIsolate(formatTime24(at)));
  }
  if (days < 7) return l10n.notificationsTimeDays(days);
  return ltrIsolate(formatShortDate(at));
}

/// "התראות לטלפון עוד לא פעילות": the demo shows notifications in the app
/// only. A banner and nothing more: there is no permission request, because
/// nothing is sent to the phone (no FCM in the demo).
class NotificationsPermissionBanner extends StatelessWidget {
  const NotificationsPermissionBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final palette = context.palette;
    return Semantics(
      container: true,
      label:
          '${l10n.notificationsPermissionTitle}. '
          '${l10n.notificationsPermissionBody}',
      excludeSemantics: true,
      child: AheadSurface(
        tone: AheadTone.butter,
        child: Padding(
          padding: EdgeInsetsDirectional.all(tokens.spaceMd),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                alignment: Alignment.center,
                decoration: ShapeDecoration(
                  shape: aheadShape(14),
                  color: Colors.white.withValues(alpha: 0.7),
                ),
                child: Icon(
                  AheadIcons.bellOff,
                  size: 21,
                  color: palette.onButter,
                ),
              ),
              SizedBox(width: tokens.spaceSm + 6),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.notificationsPermissionTitle,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.notificationsPermissionBody,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        height: 1.4,
                        color: palette.inkSoft,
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

/// "2 התראות חדשות" and, while any is unread, "לסמן הכול כנקרא".
class NotificationsHeader extends StatelessWidget {
  const NotificationsHeader({
    required this.unread,
    required this.onMarkAllRead,
    super.key,
  });

  final int unread;

  /// Null while "mark all as read" is on its way.
  final VoidCallback? onMarkAllRead;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: tokens.spaceSm,
      runSpacing: tokens.spaceXs,
      children: [
        Semantics(
          container: true,
          header: true,
          child: Text(
            l10n.notificationsUnreadCount(unread),
            style: theme.textTheme.titleMedium,
          ),
        ),
        if (unread > 0)
          TextButton(
            key: const ValueKey('notifications.mark-all-read'),
            onPressed: onMarkAllRead,
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 48),
              foregroundColor: context.palette.onBlush,
              textStyle: theme.textTheme.titleSmall,
            ),
            child: Text(l10n.notificationsMarkAllRead),
          ),
      ],
    );
  }
}

/// One notification: its type's icon, the title, the detail line and when
/// it arrived. Unread ones have a dot and a bold title, and screen readers
/// hear "לא נקראה" first, so color is never the only sign. The whole card is
/// one button.
class NotificationTile extends StatelessWidget {
  const NotificationTile({
    required this.notification,
    required this.now,
    required this.onTap,
    super.key,
  });

  final AppNotification notification;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final palette = context.palette;
    final n = notification;
    final unread = !n.read;
    final title = notificationTitle(l10n, n.type);
    final time = notificationTime(l10n, n.createdAt, now);
    final tone = palette.tone(notificationTone(n.type));
    // The detail line comes from the data (a course, an assignment, dates):
    // it keeps its own direction, but stays at the start of the card.
    final atStart = Directionality.of(context) == TextDirection.rtl
        ? TextAlign.right
        : TextAlign.left;
    return Semantics(
      container: true,
      button: true,
      label: [
        if (unread) l10n.notificationsUnread,
        title,
        if (n.text.isNotEmpty) n.text,
        time,
      ].join('. '),
      onTap: onTap,
      excludeSemantics: true,
      child: AheadCard(
        onTap: onTap,
        padding: EdgeInsetsDirectional.all(tokens.spaceMd),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: ShapeDecoration(
                shape: aheadShape(14),
                color: tone.background,
              ),
              child: Icon(
                notificationIcon(n.type),
                size: 22,
                color: tone.foreground,
              ),
            ),
            SizedBox(width: tokens.spaceSm + 4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: unread ? FontWeight.w800 : FontWeight.w500,
                    ),
                  ),
                  if (n.text.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      notificationDetail(n.text),
                      textDirection: contentDirection(context, n.text),
                      textAlign: atStart,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: palette.ink,
                      ),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    time,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: palette.inkSoft,
                    ),
                  ),
                ],
              ),
            ),
            if (unread) ...[
              SizedBox(width: tokens.spaceSm),
              Padding(
                padding: const EdgeInsetsDirectional.only(top: 6),
                child: Container(
                  key: const ValueKey('notifications.unread-dot'),
                  width: 10,
                  height: 10,
                  decoration: ShapeDecoration(
                    shape: const CircleBorder(),
                    color: palette.onBlush,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
