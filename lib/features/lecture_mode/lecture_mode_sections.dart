import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/domain/domain.dart';

/// The lecture being marked: course, number and topic (S-8 header).
class LiveLectureHeader extends StatelessWidget {
  const LiveLectureHeader({required this.live, super.key});

  final LiveLecture live;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final lecture = live.lecture;
    return AheadSurface(
      tone: AheadTone.sage,
      radius: tokens.radiusLg,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AheadPill(
              label: l10n.lectureModeLiveNow,
              icon: AheadIcons.lecture,
              tone: AheadTone.sage,
            ),
            SizedBox(height: tokens.spaceSm + 2),
            Semantics(
              header: true,
              child: Text(
                live.courseName,
                style: theme.textTheme.headlineSmall?.copyWith(fontSize: 24),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              l10n.lectureModeLectureLine(lecture.number, lecture.topic),
              style: theme.textTheme.bodyLarge?.copyWith(
                color: context.palette.inkSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Chooses the slide to mark, 1…[count] (S-8): "previous" and "next" for
/// small steps, a slider for jumps. Screen readers hear "שקופית 12 מתוך 30"
/// and hear it again whenever it changes.
class SlidePicker extends StatelessWidget {
  const SlidePicker({
    required this.slide,
    required this.count,
    required this.onChanged,
    super.key,
  });

  final int slide;
  final int count;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final palette = context.palette;
    Widget step({
      required Key key,
      required IconData icon,
      required String tooltip,
      required VoidCallback? onPressed,
    }) => IconButton(
      key: key,
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        minimumSize: const Size.square(56),
        backgroundColor: palette.canvas,
        foregroundColor: palette.ink,
        disabledBackgroundColor: palette.canvas,
      ),
      // Chevrons mirror themselves in RTL: "previous" points to the start.
      icon: Icon(icon, size: 28),
    );
    return AheadSurface(
      radius: tokens.radiusLg,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          tokens.spaceSm + 4,
          tokens.spaceMd,
          tokens.spaceSm + 4,
          count > 1 ? tokens.spaceXs : tokens.spaceMd,
        ),
        child: Column(
          children: [
            Row(
              children: [
                step(
                  key: const ValueKey('lecture-mode.slide-prev'),
                  icon: Icons.chevron_left,
                  tooltip: l10n.lectureModePreviousSlide,
                  onPressed: slide > 1 ? () => onChanged(slide - 1) : null,
                ),
                Expanded(
                  child: Semantics(
                    container: true,
                    liveRegion: true,
                    label: l10n.lectureModeSlideValue(slide, count),
                    excludeSemantics: true,
                    child: Column(
                      children: [
                        Text(
                          l10n.lectureModeSlideLabel,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: palette.inkSoft,
                          ),
                        ),
                        Text(
                          '$slide',
                          style: theme.textTheme.displaySmall?.copyWith(
                            fontSize: 44,
                            height: 1.1,
                            fontWeight: FontWeight.w600,
                            fontVariations: const [FontVariation.weight(600)],
                            color: palette.ink,
                          ),
                        ),
                        Text(
                          l10n.lectureModeSlideOf(count),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: palette.inkSoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                step(
                  key: const ValueKey('lecture-mode.slide-next'),
                  icon: Icons.chevron_right,
                  tooltip: l10n.lectureModeNextSlide,
                  onPressed: slide < count ? () => onChanged(slide + 1) : null,
                ),
              ],
            ),
            if (count > 1)
              Slider(
                value: slide.toDouble(),
                min: 1,
                max: count.toDouble(),
                divisions: count - 1,
                label: '$slide',
                semanticFormatterCallback: (value) =>
                    l10n.lectureModeSlideValue(value.round(), count),
                onChanged: (value) => onChanged(value.round()),
              ),
          ],
        ),
      ),
    );
  }
}

/// The "לא הבנתי" button (FR-9): a big circle within the thumb's reach. One
/// tap marks the slide; there is no confirmation dialog. Right after a mark
/// it shows "שקופית 12 סומנה" for a moment (NFR-2); with reduced motion the
/// change is instant.
class MarkButton extends StatelessWidget {
  const MarkButton({
    required this.slide,
    required this.confirmedSlide,
    required this.onPressed,
    super.key,
  });

  /// The slide a tap will mark.
  final int slide;

  /// The slide just marked, while the confirmation shows; otherwise null.
  final int? confirmedSlide;
  final VoidCallback onPressed;

  /// Diameter at normal text size; it grows a little with larger text.
  static const double baseSize = 188;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final palette = context.palette;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final onFill = theme.colorScheme.onPrimary;
    final fill = palette.accent;
    final confirmed = confirmedSlide;
    final face = confirmed == null
        ? _ButtonFace(
            key: const ValueKey('idle'),
            icon: AheadIcons.help,
            text: l10n.lectureModeMarkButton,
            fontSize: 30,
            color: onFill,
          )
        : _ButtonFace(
            key: ValueKey('marked-$confirmed'),
            icon: AheadIcons.confirm,
            text: l10n.lectureModeMarked(confirmed),
            fontSize: 22,
            color: onFill,
          );
    return LayoutBuilder(
      builder: (context, constraints) {
        final grown = MediaQuery.textScalerOf(context).scale(baseSize);
        final size = math.min(
          math.min(grown, baseSize * 1.3),
          constraints.maxWidth - 32,
        );
        return Semantics(
          button: true,
          label: l10n.lectureModeMarkSemantics(slide),
          onTap: onPressed,
          excludeSemantics: true,
          child: AheadPressable(
            scale: 0.96,
            child: SizedBox.square(
              dimension: size,
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: const CircleBorder(),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Color.lerp(fill, palette.paper, 0.14) ?? fill,
                      fill,
                    ],
                  ),
                  shadows: [
                    BoxShadow(
                      color: fill.withValues(alpha: 0.32),
                      blurRadius: 28,
                      spreadRadius: -4,
                      offset: const Offset(0, 14),
                    ),
                  ],
                ),
                child: Material(
                  type: MaterialType.transparency,
                  shape: const CircleBorder(),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: onPressed,
                    child: Padding(
                      padding: EdgeInsets.all(size * 0.16),
                      // Large text shrinks to fit inside the circle instead
                      // of being cut off.
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: AnimatedSwitcher(
                          duration: still
                              ? Duration.zero
                              : const Duration(milliseconds: 180),
                          child: face,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ButtonFace extends StatelessWidget {
  const _ButtonFace({
    required this.icon,
    required this.text,
    required this.fontSize,
    required this.color,
    super.key,
  });

  final IconData icon;
  final String text;
  final double fontSize;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, size: 38, color: color),
      const SizedBox(height: 8),
      Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          fontVariations: const [FontVariation.weight(700)],
          color: color,
        ),
      ),
    ],
  );
}

/// The undo snackbar's message and countdown (FR-9: 10 seconds). Screen
/// readers hear the message and the undo window once, when the snackbar
/// appears. The ticking number is for the eyes only, so a student listening
/// to the lecture isn't interrupted every second.
class UndoCountdown extends StatelessWidget {
  const UndoCountdown({
    required this.message,
    required this.hint,
    required this.secondsLeft,
    required this.total,
    super.key,
  });

  final String message;

  /// "אפשר לבטל בתוך 10 שניות מהסימון", for screen readers.
  final String hint;
  final ValueListenable<int> secondsLeft;

  /// The whole window in seconds (a full ring).
  final int total;

  @override
  Widget build(BuildContext context) {
    final style = DefaultTextStyle.of(context).style;
    final color = style.color;
    final ring = MediaQuery.textScalerOf(context).scale(30);
    return Semantics(
      container: true,
      label: '$message. $hint',
      excludeSemantics: true,
      child: Row(
        children: [
          Expanded(child: Text(message)),
          const SizedBox(width: 12),
          ValueListenableBuilder<int>(
            valueListenable: secondsLeft,
            builder: (context, seconds, _) => SizedBox.square(
              dimension: ring,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: CircularProgressIndicator(
                      value: total == 0 ? 0 : seconds / total,
                      strokeWidth: 2.5,
                      color: color,
                      backgroundColor: color?.withValues(alpha: 0.25),
                    ),
                  ),
                  Text(
                    '$seconds',
                    style: style.copyWith(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The student's marks in this lecture, newest first: slide, 24-hour time and
/// whether each mark was sent yet (FR-9, NFR-9).
class MarksSection extends StatelessWidget {
  const MarksSection({
    required this.snapshot,
    required this.onRetry,
    super.key,
  });

  final Snapshot<List<TrackedMark>> snapshot;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final snapshot = this.snapshot;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AheadSectionHeader(title: l10n.lectureModeMarksHeader),
        switch (snapshot) {
          Loading() => _Note(text: l10n.loadingLabel),
          Empty() => _Note(text: l10n.lectureModeNoMarks),
          Failed() => _Note(
            text: l10n.lectureModeMarksFailed,
            actionLabel: l10n.retryAction,
            onAction: onRetry,
          ),
          Ready(:final data) => AheadGroup(
            children: [for (final mark in data) MarkRow(mark: mark)],
          ),
        },
      ],
    );
  }
}

/// One mark: "שקופית 12", "10:41 · נשמר" (or "ממתין לשליחה" while it waits
/// to be sent, e.g. offline).
class MarkRow extends StatelessWidget {
  const MarkRow({required this.mark, super.key});

  final TrackedMark mark;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pending = mark.sync == MarkSync.pending;
    return AheadListTile(
      leadingIcon: pending ? AheadIcons.summaryWaiting : AheadIcons.done,
      tone: pending ? AheadTone.butter : AheadTone.sage,
      title: l10n.lectureModeMarkTitle(mark.mark.slide),
      subtitle: l10n.lectureModeMarkDetails(
        ltrIsolate(formatTime24(mark.mark.markedAt)),
        pending ? l10n.lectureModeMarkPending : l10n.lectureModeMarkSynced,
      ),
    );
  }
}

/// A quiet line of text in a section, with an optional action.
class _Note extends StatelessWidget {
  const _Note({required this.text, this.actionLabel, this.onAction});

  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final actionLabel = this.actionLabel;
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(horizontal: tokens.spaceLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            text,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: context.palette.inkSoft,
            ),
          ),
          if (actionLabel != null)
            TextButton(onPressed: onAction, child: Text(actionLabel)),
        ],
      ),
    );
  }
}
