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
        tokens.spaceMd + 4,
        tokens.spaceSm,
        tokens.spaceMd + 4,
        tokens.spaceSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AheadEmoji('🧠', size: 30),
          SizedBox(height: tokens.spaceSm),
          Semantics(
            header: true,
            child: Text(
              title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w800,
                fontVariations: const [FontVariation.weight(800)],
                letterSpacing: -0.4,
              ),
            ),
          ),
          SizedBox(height: tokens.spaceSm),
          Row(
            children: [
              ExcludeSemantics(
                child: Icon(
                  Icons.schedule,
                  size: 18,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              SizedBox(width: tokens.spaceXs + 2),
              Expanded(
                child: Text(
                  location == null ? when : '$when · $location',
                  style: theme.textTheme.bodyMedium?.copyWith(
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
      icon: Icons.edit_note_outlined,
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
              Icon(Icons.info_outline, color: context.palette.onButter),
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
    // Before → today → how they connect: each its own card and colour,
    // joined by a quiet connector so the progression reads at a glance.
    final parts = [
      (l10n.lecturePrepPrevious, summary.previous, AheadTone.neutral, 1),
      (l10n.lecturePrepTodayPart, summary.today, AheadTone.blush, 2),
      (l10n.lecturePrepLink, summary.link, AheadTone.lilac, 3),
    ].where((part) => part.$2 != null).toList();
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: tokens.spaceMd,
        vertical: tokens.spaceSm,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (var i = 0; i < parts.length; i++) ...[
            if (i > 0) const _PartConnector(),
            _SummaryPartCard(
              number: parts[i].$4,
              heading: parts[i].$1,
              text: parts[i].$2!,
              tone: parts[i].$3,
            ),
          ],
        ],
      ),
    );
  }
}

/// One part of the summary: a numbered heading and the text, in [tone].
class _SummaryPartCard extends StatelessWidget {
  const _SummaryPartCard({
    required this.number,
    required this.heading,
    required this.text,
    required this.tone,
  });

  final int number;
  final String heading;
  final String text;
  final AheadTone tone;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final palette = context.palette;
    final accent = tone == AheadTone.neutral
        ? palette.onPowder
        : palette.tone(tone).foreground;
    return AheadCard(
      tone: tone,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ExcludeSemantics(
                child: Container(
                  width: 26,
                  height: 26,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: accent,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$number',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              SizedBox(width: tokens.spaceSm),
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    heading,
                    style: theme.textTheme.titleSmall?.copyWith(color: accent),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: tokens.spaceSm),
          Text(text, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}

/// The quiet arrow between two summary parts. Decorative.
class _PartConnector extends StatelessWidget {
  const _PartConnector();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox(
        height: 28,
        child: Icon(
          Icons.arrow_downward_rounded,
          size: 18,
          color: context.palette.inkSoft.withValues(alpha: 0.6),
        ),
      ),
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
        AheadSectionHeader(emoji: '📚', title: l10n.lecturePrepMaterialsHeader),
        AheadGroup(
          children: [
            for (final material in materials)
              AheadListTile(
                leadingIcon: Icons.description_outlined,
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
