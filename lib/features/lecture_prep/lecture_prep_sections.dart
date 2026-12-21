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
        tokens.spaceLg,
        tokens.spaceMd,
        tokens.spaceLg,
        tokens.spaceSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ExcludeSemantics(
            child: AheadSurface(
              tone: AheadTone.lilac,
              radius: 21,
              child: SizedBox.square(
                dimension: 60,
                child: Center(child: AheadEmoji('🧠', size: 30)),
              ),
            ),
          ),
          SizedBox(height: tokens.spaceMd),
          Semantics(
            header: true,
            child: Text(
              title,
              style: theme.textTheme.headlineMedium?.copyWith(height: 1.2),
            ),
          ),
          SizedBox(height: tokens.spaceSm),
          Row(
            children: [
              ExcludeSemantics(
                child: Icon(
                  AheadIcons.time,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(width: tokens.spaceXs + 2),
              Expanded(
                child: Text(
                  location == null ? when : '$when · $location',
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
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

/// "סיכום לדוגמה (הדגמה)": on every [SummaryOrigin.sample] summary, in place
/// of the AI label (never both).
class SampleSummaryLabel extends StatelessWidget {
  const SampleSummaryLabel({super.key});

  @override
  Widget build(BuildContext context) {
    return AheadPill(
      label: AppLocalizations.of(context).lecturePrepSampleLabel,
      icon: AheadIcons.sample,
      tone: AheadTone.powder,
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
        child: AheadCard(
          tone: AheadTone.butter,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(AheadIcons.info, color: context.palette.onButter),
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
    // Before → today → how they connect: one card read as a short story,
    // with a numbered line running through it.
    final parts = [
      (l10n.lecturePrepPrevious, summary.previous, AheadTone.powder, 1),
      (l10n.lecturePrepTodayPart, summary.today, AheadTone.blush, 2),
      (l10n.lecturePrepLink, summary.link, AheadTone.lilac, 3),
    ].where((part) => part.$2 != null).toList();
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: tokens.spaceMd,
        vertical: tokens.spaceSm + 4,
      ),
      child: AheadCard(
        radius: tokens.radiusXl,
        padding: const EdgeInsetsDirectional.fromSTEB(20, 24, 22, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (i, part) in parts.indexed)
              _SummaryStep(
                number: part.$4,
                heading: part.$1,
                text: part.$2!,
                tone: part.$3,
                last: i == parts.length - 1,
              ),
          ],
        ),
      ),
    );
  }
}

/// One step of the summary: a numbered marker on the running line, a heading
/// and the text.
class _SummaryStep extends StatelessWidget {
  const _SummaryStep({
    required this.number,
    required this.heading,
    required this.text,
    required this.tone,
    required this.last,
  });

  final int number;
  final String heading;
  final String text;
  final AheadTone tone;
  final bool last;

  static const _marker = 34.0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final palette = context.palette;
    final colors = palette.tone(tone);
    return Stack(
      children: [
        if (!last)
          PositionedDirectional(
            start: _marker / 2 - 1,
            top: _marker + 6,
            bottom: 6,
            child: Container(
              width: 2,
              decoration: ShapeDecoration(
                shape: const StadiumBorder(),
                color: palette.hairline,
              ),
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ExcludeSemantics(
              child: MediaQuery.withNoTextScaling(
                child: Container(
                  width: _marker,
                  height: _marker,
                  alignment: Alignment.center,
                  decoration: ShapeDecoration(
                    shape: const CircleBorder(),
                    color: colors.background,
                  ),
                  child: Text(
                    '$number',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colors.foreground,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Padding(
                padding: const EdgeInsetsDirectional.only(top: 5, bottom: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        heading,
                        style: theme.textTheme.labelLarge?.copyWith(
                          fontSize: 15,
                          color: colors.foreground,
                        ),
                      ),
                    ),
                    SizedBox(height: tokens.spaceXs),
                    Text(
                      text,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontSize: 17,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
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
        AheadIcons.summaryWaiting,
        l10n.lecturePrepPreparingTitle,
        l10n.lecturePrepPreparingBody,
      ),
      SummaryStatus.noMaterials => (
        AheadIcons.noMaterials,
        l10n.lecturePrepNoMaterialsTitle,
        l10n.lecturePrepNoMaterialsBody,
      ),
      SummaryStatus.unavailable ||
      SummaryStatus.ready ||
      SummaryStatus.partial => (
        AheadIcons.offline,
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
        tone: AheadTone.powder,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AheadIconTile(icon: icon),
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
      final palette = context.palette;
      return IconButton(
        isSelected: isSelected,
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(52, 52)),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected)
                ? (value == Rating.up ? palette.sage : palette.blush)
                : palette.canvas,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled)
                ? palette.inkSoft.withValues(alpha: 0.5)
                : s.contains(WidgetState.selected)
                ? (value == Rating.up ? palette.onSage : palette.onBlush)
                : palette.ink,
          ),
        ),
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
      child: AheadCard(
        padding: EdgeInsetsDirectional.fromSTEB(
          tokens.spaceMd,
          tokens.spaceSm,
          tokens.spaceSm,
          tokens.spaceSm,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                l10n.lecturePrepRateQuestion,
                style: theme.textTheme.titleMedium,
              ),
            ),
            button(
              Rating.up,
              AheadIcons.thumbUp,
              AheadIcons.thumbUpFilled,
              l10n.lecturePrepRateUp,
            ),
            SizedBox(width: tokens.spaceXs),
            button(
              Rating.down,
              AheadIcons.thumbDown,
              AheadIcons.thumbDownFilled,
              l10n.lecturePrepRateDown,
            ),
          ],
        ),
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
        AheadGroup(
          children: [
            for (final material in materials)
              AheadListTile(
                leadingIcon: AheadIcons.material,
                tone: AheadTone.powder,
                title: material.title,
                subtitle: l10n.lecturePrepMaterialUpdated(
                  ltrIsolate(formatShortDate(material.updatedAt)),
                ),
              ),
          ],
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
              icon: AheadIcons.lecture,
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
