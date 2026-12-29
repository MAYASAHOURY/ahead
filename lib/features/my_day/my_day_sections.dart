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
    final day = switch (calendarDaysBetween(today, lecture.start)) {
      0 => l10n.myDayToday,
      1 => l10n.myDayTomorrow,
      _ => ltrIsolate(formatShortDate(lecture.start)),
    };
    final ready = card.summaryStatus == SummaryStatus.ready;
    return AheadCard(
      onTap: onTap,
      semanticLabel: semantics,
      tone: AheadTone.blush,
      radius: tokens.radiusXl,
      gradient: const LinearGradient(
        begin: AlignmentDirectional.topStart,
        end: AlignmentDirectional.bottomEnd,
        colors: [Color(0xFFFDF0DC), Color(0xFFFADDE2), Color(0xFFF0D3EA)],
        stops: [0, 0.5, 1],
      ),
      padding: EdgeInsetsDirectional.zero,
      child: Stack(
        children: [
          const PositionedDirectional(top: -70, end: -50, child: _HeroLight()),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(22, 18, 22, 18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // The clock leads: it is what a student looks for first.
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: tokens.spaceSm,
                  runSpacing: tokens.spaceXs,
                  children: [
                    Text(
                      day,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontSize: 17,
                        color: palette.accent,
                      ),
                    ),
                    if (location != null)
                      _GlassLabel(icon: AheadIcons.place, label: location),
                  ],
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      formatTime24(lecture.start),
                      textDirection: TextDirection.ltr,
                      maxLines: 1,
                      softWrap: false,
                      style: theme.textTheme.displayLarge?.copyWith(
                        fontSize: 64,
                        height: 1.05,
                        fontWeight: FontWeight.w500,
                        fontVariations: const [FontVariation.weight(500)],
                        letterSpacing: -2,
                        color: palette.ink,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: tokens.spaceSm),
                Text(
                  card.courseName,
                  style: theme.textTheme.headlineSmall?.copyWith(fontSize: 25),
                ),
                const SizedBox(height: 2),
                Text(
                  line,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontSize: 17,
                    color: palette.inkSoft,
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: tokens.spaceSm,
                  runSpacing: tokens.spaceSm,
                  children: [
                    _GlassLabel(
                      icon: ready
                          ? AheadIcons.summaryReady
                          : AheadIcons.summaryWaiting,
                      label: status,
                    ),
                    _HeroAction(label: l10n.myDayOpenSummary),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The lecture happening now (FR-8): one tap opens lecture mode (S-8,
/// NFR-12). My Day shows it above the next lecture, only while a lecture is
/// live.
class LiveLectureEntry extends StatelessWidget {
  const LiveLectureEntry({required this.live, required this.onTap, super.key});

  final LiveLecture live;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AheadGroup(
      children: [
        AheadListTile(
          leadingIcon: AheadIcons.lecture,
          tone: AheadTone.sage,
          title: l10n.myDayLectureModeTitle,
          subtitle: l10n.myDayLectureModeNow(
            live.courseName,
            live.lecture.number,
          ),
          onTap: onTap,
        ),
      ],
    );
  }
}

/// A soft orb of light in the hero's far corner. Decorative.
class _HeroLight extends StatelessWidget {
  const _HeroLight();

  @override
  Widget build(BuildContext context) => Container(
    width: 240,
    height: 240,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      gradient: RadialGradient(
        colors: [
          Colors.white.withValues(alpha: 0.75),
          Colors.white.withValues(alpha: 0),
        ],
      ),
    ),
  );
}

/// A frosted capsule on the hero: room, or summary status.
class _GlassLabel extends StatelessWidget {
  const _GlassLabel({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: StadiumBorder(
          side: BorderSide(color: Colors.white.withValues(alpha: 0.8)),
        ),
        color: Colors.white.withValues(alpha: 0.6),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(11, 7, 13, 7),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 15, color: palette.accent),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(fontSize: 13.5),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Looks like the hero's button; the whole card is the real one.
class _HeroAction extends StatelessWidget {
  const _HeroAction({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: const StadiumBorder(),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color.lerp(palette.ink, Colors.white, 0.18) ?? palette.ink,
            palette.ink,
          ],
        ),
        shadows: [
          BoxShadow(
            color: palette.ink.withValues(alpha: 0.28),
            blurRadius: 16,
            spreadRadius: -2,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(18, 11, 12, 11),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelLarge?.copyWith(
                  fontSize: 15,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right, size: 20, color: Colors.white),
          ],
        ),
      ),
    );
  }
}

/// One row of "הרצאות היום": time and course, then lecture and room.
class TodayLectureTile extends StatelessWidget {
  const TodayLectureTile({required this.card, required this.onTap, super.key});

  final LectureCard card;
  final VoidCallback onTap;

  /// Where the text begins, for the separators between rows.
  static const double textStart = 38;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    final lecture = card.lecture;
    final location = lecture.location;
    final line = l10n.myDayLectureLine(lecture.number, lecture.topic);
    return ListTile(
      contentPadding: const EdgeInsetsDirectional.fromSTEB(20, 4, 16, 4),
      minLeadingWidth: 4,
      // A calendar-style colour bar: time and course carry the row.
      leading: ExcludeSemantics(
        child: Container(
          width: 4,
          height: 42,
          decoration: ShapeDecoration(
            shape: const StadiumBorder(),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [palette.accent.withValues(alpha: 0.55), palette.accent],
            ),
          ),
        ),
      ),
      title: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: ltrIsolate(formatTime24(lecture.start)),
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontVariations: [FontVariation.weight(700)],
              ),
            ),
            TextSpan(text: ' · ${card.courseName}'),
          ],
        ),
      ),
      subtitle: Text(location == null ? line : '$line · $location'),
      trailing: Icon(
        Icons.chevron_right,
        size: 22,
        color: palette.inkSoft.withValues(alpha: 0.7),
      ),
      onTap: onTap,
    );
  }
}

/// "אין מטלות להגשה השבוע.", as a small moment of relief.
class NothingDueMessage extends StatelessWidget {
  const NothingDueMessage({super.key});

  @override
  Widget build(BuildContext context) => _CalmCard(
    emoji: '✨',
    text: AppLocalizations.of(context).myDayNothingDueThisWeek,
  );
}

/// A sage card with one emoji and a sentence.
class _CalmCard extends StatelessWidget {
  const _CalmCard({required this.emoji, required this.text});

  final String emoji;
  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(horizontal: tokens.spaceMd),
      child: AheadCard(
        tone: AheadTone.sage,
        child: Row(
          children: [
            AheadEmoji(emoji, size: 30),
            SizedBox(width: tokens.spaceMd),
            Expanded(
              child: Text(text, style: Theme.of(context).textTheme.bodyLarge),
            ),
          ],
        ),
      ),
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
    final next = this.next;
    final text = next == null
        ? l10n.myDayNoLecturesToday
        : '${l10n.myDayNoLecturesToday}. ${l10n.myDayNextAssignment(next.assignment.title, next.courseName, formatDueDate(next.assignment.dueAt))}';
    return _CalmCard(emoji: '🌿', text: text);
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
    final daysLeft = calendarDaysBetween(today, due);
    final previous = item.previousDueAt;
    // Colour says how close it is; the label says it in words.
    final tone = item.submitted
        ? AheadTone.sage
        : daysLeft <= 1
        ? AheadTone.blush
        : daysLeft <= 3
        ? AheadTone.butter
        : AheadTone.powder;
    return ListTile(
      contentPadding: const EdgeInsetsDirectional.fromSTEB(16, 6, 16, 6),
      titleAlignment: ListTileTitleAlignment.titleHeight,
      leading: AheadDateTile(date: due, tone: tone),
      title: Text(item.assignment.title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${item.courseName} · ${l10n.myDayDueOn(formatDueDate(due))}'),
          SizedBox(height: tokens.spaceSm),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              AheadPill(
                tone: tone,
                icon: item.submitted ? AheadIcons.done : AheadIcons.time,
                label: item.submitted
                    ? l10n.myDaySubmitted
                    : l10n.myDayDaysLeft(daysLeft),
              ),
              if (item.deadlineChanged && previous != null)
                AheadDeadlineChangedTag(from: previous, to: due),
            ],
          ),
        ],
      ),
      trailing: Icon(
        Icons.chevron_right,
        size: 22,
        color: context.palette.inkSoft.withValues(alpha: 0.7),
      ),
      onTap: onTap,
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
                    color: context.palette.onButter,
                  ),
                ),
                SizedBox(width: tokens.spaceSm + 6),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.myDayNotificationsOffTitle,
                        style: theme.textTheme.titleMedium,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        l10n.myDayNotificationsOffBody,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.4,
                          color: context.palette.inkSoft,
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
