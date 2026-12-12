import 'package:flutter/material.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/domain/domain.dart';

// The parts of S-7 (PRD D3 §6), top to bottom.

/// "היום, 10:00" / "מחר, 10:00" / "17.12, 10:00" (same rules as D1).
String formatLectureWhen(AppLocalizations l10n, DateTime now, DateTime value) {
  final day = switch (calendarDaysBetween(now, value)) {
    0 => l10n.lecturePrepToday,
    1 => l10n.lecturePrepTomorrow,
    _ => ltrIsolate(formatShortDate(value)),
  };
  return l10n.lecturePrepWhen(day, ltrIsolate(formatTime24(value)));
}

/// "מבני נתונים · הרצאה 6 · רקורסיה", then when and where. Without
/// [courseName] (courses not imported yet, or still loading) the course part
/// is left out.
class LectureHeader extends StatelessWidget {
  const LectureHeader({
    required this.lecture,
    required this.courseName,
    required this.now,
    super.key,
  });

  final Lecture lecture;
  final String? courseName;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final courseName = this.courseName;
    final location = lecture.location;
    final title = courseName == null
        ? l10n.lecturePrepHeaderNoCourse(lecture.number, lecture.topic)
        : l10n.lecturePrepHeader(courseName, lecture.number, lecture.topic);
    final when = formatLectureWhen(l10n, now, lecture.start);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        tokens.spaceMd,
        tokens.spaceMd,
        tokens.spaceMd,
        tokens.spaceXs,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: theme.textTheme.titleLarge),
          ),
          SizedBox(height: tokens.spaceXs),
          Text(
            location == null ? when : '$when · $location',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// "סיכום לדוגמה (הדגמה)": on every [SummaryOrigin.sample] summary, in place
/// of the AI label (never both).
class SampleSummaryLabel extends StatelessWidget {
  const SampleSummaryLabel({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final foreground = theme.colorScheme.onSecondaryContainer;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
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
              Icons.edit_note_outlined,
              size: theme.textTheme.labelMedium?.fontSize,
              color: foreground,
            ),
            SizedBox(width: tokens.spaceXs),
            Flexible(
              child: Text(
                AppLocalizations.of(context).lecturePrepSampleLabel,
                style: theme.textTheme.labelMedium?.copyWith(color: foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "סיכום חלקי · מבוסס על נושא ההרצאה בסילבוס בלבד" (PRD §14).
class PartialSummaryNote extends StatelessWidget {
  const PartialSummaryNote({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.tokens;
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: tokens.spaceMd,
          vertical: tokens.spaceSm,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(Icons.info_outline, color: theme.colorScheme.primary),
            SizedBox(width: tokens.spaceSm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.lecturePrepPartialLabel,
                    style: theme.textTheme.titleSmall,
                  ),
                  Text(
                    l10n.lecturePrepPartialHelp,
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The three parts (FR-7). A part that is null is left out entirely, with no
/// empty heading. Plain text only: summary text is untrusted.
class SummaryParts extends StatelessWidget {
  const SummaryParts({required this.summary, super.key});

  final LectureSummary summary;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final parts = [
      (l10n.lecturePrepPrevious, summary.previous),
      (l10n.lecturePrepTodayPart, summary.today),
      (l10n.lecturePrepLink, summary.link),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (heading, text) in parts)
          if (text != null) ...[
            AheadSectionHeader(title: heading),
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(
                tokens.spaceMd,
                0,
                tokens.spaceMd,
                tokens.spaceSm,
              ),
              child: Text(text, style: theme.textTheme.bodyLarge),
            ),
          ],
      ],
    );
  }
}

/// The honest message when there is no summary to read (US-3): preparing,
/// no materials yet, or unavailable. Never any summary text.
class SummaryStatusMessage extends StatelessWidget {
  const SummaryStatusMessage({required this.status, super.key});

  final SummaryStatus status;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final (icon, title, body) = switch (status) {
      SummaryStatus.preparing => (
        Icons.hourglass_top_outlined,
        l10n.lecturePrepPreparingTitle,
        l10n.lecturePrepPreparingBody,
      ),
      SummaryStatus.noMaterials => (
        Icons.folder_off_outlined,
        l10n.lecturePrepNoMaterialsTitle,
        l10n.lecturePrepNoMaterialsBody,
      ),
      SummaryStatus.unavailable ||
      SummaryStatus.ready ||
      SummaryStatus.partial => (
        Icons.cloud_off_outlined,
        l10n.lecturePrepUnavailableTitle,
        l10n.lecturePrepUnavailableBody,
      ),
    };
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: tokens.spaceMd,
        vertical: tokens.spaceSm,
      ),
      child: AheadCard(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: theme.colorScheme.primary),
            SizedBox(width: tokens.spaceMd),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    header: true,
                    child: Text(title, style: theme.textTheme.titleMedium),
                  ),
                  SizedBox(height: tokens.spaceXs),
                  Text(body, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 👍/👎 (FR-18). The chosen one is filled and reported as selected; both are
/// disabled while a rating is being saved.
class SummaryRating extends StatelessWidget {
  const SummaryRating({
    required this.rating,
    required this.saving,
    required this.onRate,
    super.key,
  });

  final Rating? rating;
  final bool saving;
  final ValueChanged<Rating> onRate;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.tokens;
    final theme = Theme.of(context);

    Widget button(Rating value, IconData icon, IconData selected, String tip) {
      final isSelected = rating == value;
      return IconButton(
        isSelected: isSelected,
        icon: Icon(icon),
        selectedIcon: Icon(selected),
        tooltip: tip,
        // Tapping the current choice again changes nothing.
        onPressed: saving
            ? null
            : () {
                if (!isSelected) onRate(value);
              },
      );
    }

    return Padding(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: tokens.spaceMd,
        vertical: tokens.spaceSm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.lecturePrepRateQuestion,
              style: theme.textTheme.titleSmall,
            ),
          ),
          button(
            Rating.up,
            Icons.thumb_up_outlined,
            Icons.thumb_up,
            l10n.lecturePrepRateUp,
          ),
          SizedBox(width: tokens.spaceXs),
          button(
            Rating.down,
            Icons.thumb_down_outlined,
            Icons.thumb_down,
            l10n.lecturePrepRateDown,
          ),
        ],
      ),
    );
  }
}

/// "החומרים המקוריים": name and last update. Not tappable in Sprint 01 (no
/// Moodle connection yet).
class MaterialsList extends StatelessWidget {
  const MaterialsList({required this.materials, super.key});

  final List<CourseMaterial> materials;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AheadSectionHeader(title: l10n.lecturePrepMaterialsHeader),
        for (final material in materials)
          AheadListTile(
            leadingIcon: Icons.description_outlined,
            title: material.title,
            subtitle: l10n.lecturePrepMaterialUpdated(
              ltrIsolate(formatShortDate(material.updatedAt)),
            ),
          ),
      ],
    );
  }
}

/// "מצב הרצאה" (S-8) is shown but disabled until next sprint.
class LectureModeTeaser extends StatelessWidget {
  const LectureModeTeaser({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.tokens;
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        tokens.spaceMd,
        tokens.spaceMd,
        tokens.spaceMd,
        0,
      ),
      child: MergeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AheadSecondaryButton(
              label: l10n.lecturePrepLectureMode,
              icon: Icons.co_present_outlined,
              onPressed: null,
            ),
            SizedBox(height: tokens.spaceXs),
            Text(
              l10n.lecturePrepNextSprint,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
