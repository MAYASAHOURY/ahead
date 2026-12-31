import 'dart:async';

import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl show Bidi, TextDirection;

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/practice/practice_memory.dart';

/// Shows [text] in S-9's snackbar, replacing the one before at once.
void showPracticeMessage(BuildContext context, String text) {
  ScaffoldMessenger.maybeOf(context)
    ?..removeCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// Keeps Latin text and formulas readable inside Hebrew (RTL).
///
/// Without this, `O(k)` in a Hebrew sentence shows as `(O(k`: its closing
/// bracket takes the sentence's direction. Every run of two or more
/// characters that starts and ends with a Latin letter, a digit or a
/// matched bracket, such as `O(k)`, `O(log n)` or `Round Robin`, is wrapped
/// in a left-to-right isolate. Hebrew, single letters and unmatched
/// brackets are left as they are. Only the display changes: screen readers
/// ignore the isolate marks.
String isolateLtrRuns(String text) =>
    text.replaceAllMapped(_ltrCandidate, (match) {
      final run = match[0]!;
      var start = 0;
      var end = run.length;
      while (true) {
        while (end > start && !_ltrEnd.hasMatch(run[end - 1])) {
          end--;
        }
        if (end - start < 2) return run;
        final part = run.substring(start, end);
        final opens = _count(part, '([{');
        final closes = _count(part, ')]}');
        if (')]}'.contains(part[part.length - 1]) && closes > opens) {
          end--;
        } else if ('([{'.contains(part[0]) && opens > closes) {
          start++;
          while (start < end && run[start] == ' ') {
            start++;
          }
        } else {
          return '${run.substring(0, start)}${ltrIsolate(part)}'
              '${run.substring(end)}';
        }
      }
    });

/// A run that may hold Latin text: from a Latin letter, a digit or an
/// opening bracket, over the characters formulas and names use.
final RegExp _ltrCandidate = RegExp(
  r"[A-Za-z0-9(\[{][A-Za-z0-9 '’()\[\]{}<>+\-*/^=.,:;_|²³#]*",
);

/// The characters an isolated run may end with.
final RegExp _ltrEnd = RegExp(r'[A-Za-z0-9)\]}²³+#]');

int _count(String text, String characters) =>
    text.split('').where(characters.contains).length;

/// The direction of course content: an explanation, a question or an option.
///
/// It follows the content, not the app's language: a Hebrew question reads
/// right to left in the English app too, and an English one left to right
/// in the Hebrew app. Text with no letters or digits keeps the app's
/// direction.
TextDirection contentDirection(BuildContext context, String text) =>
    switch (intl.Bidi.estimateDirectionOfText(text)) {
      intl.TextDirection.RTL => TextDirection.rtl,
      intl.TextDirection.LTR => TextDirection.ltr,
      _ => Directionality.of(context),
    };

/// S-9 header: the course, the lecture and how many slides the student
/// marked in it.
class PracticeHeader extends StatelessWidget {
  const PracticeHeader({
    required this.lecture,
    required this.courseName,
    required this.markCount,
    super.key,
  });

  final Lecture lecture;

  /// Null until "my courses" arrives (or if it fails): the line is left out.
  final String? courseName;
  final int markCount;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final courseName = this.courseName;
    return AheadSurface(
      tone: AheadTone.lilac,
      radius: tokens.radiusLg,
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // One heading for screen readers: the course and the lecture.
            Semantics(
              container: true,
              header: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (courseName != null)
                    Text(
                      courseName,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: context.palette.onLilac,
                      ),
                    ),
                  Text(
                    l10n.practiceHeaderLine(lecture.number, lecture.topic),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontSize: 24,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 2),
            Semantics(
              container: true,
              child: Text(
                l10n.practiceMarkedCount(markCount),
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: context.palette.inkSoft,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// An explanation that is still being prepared (US-5).
class PreparingExplanationCard extends StatelessWidget {
  const PreparingExplanationCard({required this.mark, super.key});

  final ConfusionMark mark;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _ItemCard(
      children: [
        _ItemHeader(
          mark: mark,
          icon: AheadIcons.summaryWaiting,
          tone: AheadTone.butter,
        ),
        _StatusText(
          title: l10n.practicePreparingTitle,
          body: l10n.practicePreparingBody,
        ),
      ],
    );
  }
}

/// An explanation that could not be prepared (US-5 error): "try again", or
/// the slide in the lecture's original materials.
class FailedExplanationCard extends StatefulWidget {
  const FailedExplanationCard({
    required this.mark,
    required this.repository,
    required this.onOpenMaterials,
    super.key,
  });

  final ConfusionMark mark;
  final PracticeRepository repository;
  final VoidCallback onOpenMaterials;

  @override
  State<FailedExplanationCard> createState() => _FailedExplanationCardState();
}

class _FailedExplanationCardState extends State<FailedExplanationCard> {
  /// A retry is on its way: the button waits for it (one request per tap).
  var _retrying = false;

  Future<void> _retry() async {
    if (_retrying) return;
    setState(() => _retrying = true);
    final result = await widget.repository.retryExplanation(widget.mark.id);
    // Ok: the list shows "ההסבר בהכנה" next, in place of this card.
    if (!mounted) return;
    setState(() => _retrying = false);
    final l10n = AppLocalizations.of(context);
    switch (result) {
      case Ok():
        break;
      case Err(error: DomainError(kind: DomainErrorKind.notFound)):
        showPracticeMessage(context, l10n.practiceRetryGone);
      case Err(error: DomainError(kind: DomainErrorKind.invalidInput)):
        showPracticeMessage(context, l10n.practiceRetryUnavailable);
      case Err():
        showPracticeMessage(context, l10n.practiceRetryFailed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.tokens;
    return _ItemCard(
      children: [
        _ItemHeader(
          mark: widget.mark,
          icon: AheadIcons.error,
          tone: AheadTone.blush,
        ),
        _StatusText(
          title: l10n.practiceFailedTitle,
          body: l10n.practiceFailedBody(widget.mark.slide),
        ),
        SizedBox(height: tokens.spaceSm),
        Wrap(
          spacing: tokens.spaceSm,
          runSpacing: tokens.spaceXs,
          children: [
            AheadSecondaryButton(
              key: const ValueKey('practice.retry'),
              label: l10n.practiceRetry,
              onPressed: _retrying ? null : () => unawaited(_retry()),
            ),
            AheadSecondaryButton(
              label: l10n.practiceOpenMaterials,
              icon: AheadIcons.material,
              onPressed: widget.onOpenMaterials,
            ),
          ],
        ),
      ],
    );
  }
}

/// A ready explanation (FR-10): the text as plain text, its labels, its
/// practice questions (FR-11) and, last as in the PRD wireframe, the
/// student's 👍/👎 (FR-18).
class ExplanationCard extends StatefulWidget {
  const ExplanationCard({
    required this.mark,
    required this.explanation,
    required this.repository,
    required this.memory,
    super.key,
  });

  final ConfusionMark mark;
  final Explanation explanation;
  final PracticeRepository repository;
  final PracticeMemory memory;

  @override
  State<ExplanationCard> createState() => _ExplanationCardState();
}

class _ExplanationCardState extends State<ExplanationCard> {
  /// The rating being saved. While set, both buttons wait (one request).
  Rating? _pending;

  /// The rating saved from here, shown until the stream catches up with it.
  Rating? _saved;

  @override
  void didUpdateWidget(ExplanationCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_saved != null && widget.explanation.myRating == _saved) _saved = null;
  }

  Future<void> _rate(Rating rating) async {
    setState(() => _pending = rating);
    final result = await widget.repository.rateExplanation(
      widget.explanation.id,
      rating,
    );
    if (!mounted) return;
    setState(() {
      _pending = null;
      if (result is Ok<void>) _saved = rating;
    });
    if (result is Err<void>) {
      showPracticeMessage(
        context,
        AppLocalizations.of(context).practiceRateFailed,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    return _ItemCard(
      children: [
        _ItemHeader(
          mark: widget.mark,
          icon: AheadIcons.summaryReady,
          tone: AheadTone.lilac,
        ),
        SizedBox(height: tokens.spaceSm),
        // Each part is its own stop for screen readers, in reading order.
        Semantics(
          container: true,
          child: Wrap(
            spacing: tokens.spaceXs,
            runSpacing: tokens.spaceXs,
            children: const [AiGeneratedLabel(), DemoContentLabel()],
          ),
        ),
        SizedBox(height: tokens.spaceSm),
        // Plain text: AI output is never rendered as markup.
        Semantics(
          container: true,
          child: Text(
            isolateLtrRuns(widget.explanation.body),
            textDirection: contentDirection(context, widget.explanation.body),
            style: theme.textTheme.bodyLarge,
          ),
        ),
        Divider(height: tokens.spaceLg * 2, color: context.palette.hairline),
        PracticeQuestions(
          explanationId: widget.explanation.id,
          repository: widget.repository,
          memory: widget.memory,
        ),
        Divider(height: tokens.spaceLg * 2, color: context.palette.hairline),
        ExplanationRating(
          rating: _pending ?? _saved ?? widget.explanation.myRating,
          saving: _pending != null,
          onRate: (rating) => unawaited(_rate(rating)),
        ),
      ],
    );
  }
}

/// "תוכן הדגמה": in the demo the explanations and questions are written by
/// hand, so they carry this next to the AI label.
class DemoContentLabel extends StatelessWidget {
  const DemoContentLabel({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.practiceDemoContentSemantics,
      excludeSemantics: true,
      child: AheadPill(
        label: l10n.practiceDemoContent,
        icon: AheadIcons.sample,
        tone: AheadTone.butter,
      ),
    );
  }
}

/// "ההסבר עזר לך?" with 👍/👎 (FR-18). The choice can change; tapping the
/// current one again changes nothing.
class ExplanationRating extends StatelessWidget {
  const ExplanationRating({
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
    final palette = context.palette;

    Widget button({
      required String key,
      required Rating value,
      required IconData icon,
      required IconData selectedIcon,
      required String tooltip,
    }) {
      final isSelected = rating == value;
      final up = value == Rating.up;
      return IconButton(
        key: ValueKey(key),
        isSelected: isSelected,
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size(52, 52)),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected)
                ? (up ? palette.sage : palette.blush)
                : palette.canvas,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.disabled)
                ? palette.inkSoft.withValues(alpha: 0.5)
                : s.contains(WidgetState.selected)
                ? (up ? palette.onSage : palette.onBlush)
                : palette.ink,
          ),
        ),
        icon: Icon(icon),
        selectedIcon: Icon(selectedIcon),
        tooltip: tooltip,
        onPressed: saving
            ? null
            : () {
                if (!isSelected) onRate(value);
              },
      );
    }

    return Row(
      children: [
        Expanded(
          child: Semantics(
            container: true,
            child: Text(
              l10n.practiceRateQuestion,
              style: theme.textTheme.titleSmall,
            ),
          ),
        ),
        button(
          key: 'practice.rate.up',
          value: Rating.up,
          icon: AheadIcons.thumbUp,
          selectedIcon: AheadIcons.thumbUpFilled,
          tooltip: l10n.practiceRateUp,
        ),
        SizedBox(width: tokens.spaceXs),
        button(
          key: 'practice.rate.down',
          value: Rating.down,
          icon: AheadIcons.thumbDown,
          selectedIcon: AheadIcons.thumbDownFilled,
          tooltip: l10n.practiceRateDown,
        ),
      ],
    );
  }
}

/// The explanation's practice questions (FR-11), one at a time: choose an
/// option, get feedback at once, then "השאלה הבאה"; after the last one, the
/// score. The first answer is final, and the correct option is known only
/// from the repository's feedback, never before a choice.
class PracticeQuestions extends StatefulWidget {
  const PracticeQuestions({
    required this.explanationId,
    required this.repository,
    required this.memory,
    super.key,
  });

  final String explanationId;
  final PracticeRepository repository;
  final PracticeMemory memory;

  @override
  State<PracticeQuestions> createState() => _PracticeQuestionsState();
}

class _PracticeQuestionsState extends State<PracticeQuestions> {
  late Stream<Snapshot<List<PracticeQuestion>>> _questions;

  /// An answer is on its way: the options wait for it (one answer per tap).
  var _answering = false;

  /// Questions whose saved answer is not the option tapped now: the student
  /// had answered them before, and the first answer is final.
  final Set<String> _answeredBefore = {};

  @override
  void initState() {
    super.initState();
    _questions = widget.repository.watchPractice(widget.explanationId);
  }

  @override
  void didUpdateWidget(PracticeQuestions oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.explanationId != widget.explanationId ||
        !identical(oldWidget.repository, widget.repository)) {
      _questions = widget.repository.watchPractice(widget.explanationId);
    }
  }

  void _reload() => setState(
    () => _questions = widget.repository.watchPractice(widget.explanationId),
  );

  Future<void> _answer(PracticeQuestion question, int option) async {
    if (_answering || widget.memory.answerOf(question.id) != null) return;
    setState(() => _answering = true);
    final Result<AnswerFeedback> result;
    try {
      result = await widget.repository.answer(
        questionId: question.id,
        option: option,
      );
    } finally {
      if (mounted) setState(() => _answering = false);
    }
    // Remembered even if this card is gone by now: the answer is final.
    if (result case Ok(value: final feedback)) {
      widget.memory.rememberAnswer(question.id, feedback);
    }
    if (!mounted) return;
    final l10n = AppLocalizations.of(context);
    switch (result) {
      case Ok(value: final feedback):
        setState(() {
          if (feedback.chosen != option) _answeredBefore.add(question.id);
        });
      case Err(error: DomainError(kind: DomainErrorKind.notFound)):
        showPracticeMessage(context, l10n.practiceAnswerGone);
      case Err():
        showPracticeMessage(context, l10n.practiceAnswerFailed);
    }
  }

  /// The question and its number: scrolled into view on "לשאלה הבאה".
  final GlobalKey _questionKey = GlobalKey();

  void _goTo(int index) {
    setState(
      () => widget.memory.rememberQuestionIndex(widget.explanationId, index),
    );
    // The card gets shorter, and the next question could start above the
    // screen (large text): bring its start into view, once laid out.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final question = _questionKey.currentContext;
      if (!mounted || question == null) return;
      unawaited(
        Scrollable.ensureVisible(
          question,
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 250),
          alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return StreamBuilder<Snapshot<List<PracticeQuestion>>>(
      stream: _questions,
      builder: (context, snap) => switch (snap.data) {
        null || Loading() => _QuietLine(text: l10n.loadingLabel),
        Failed() => _QuietLine(
          text: l10n.practiceQuestionsFailed,
          actionLabel: l10n.retryAction,
          onAction: _reload,
        ),
        Empty() => _QuietLine(text: l10n.practiceNoQuestions),
        // PRD §11: questions without a valid answer are not shown.
        Ready(:final data) => _flow(context, [
          for (final q in data)
            if (q.isValid) q,
        ]),
      },
    );
  }

  Widget _flow(BuildContext context, List<PracticeQuestion> questions) {
    final l10n = AppLocalizations.of(context);
    // PRD §11: with fewer than 2 valid questions, the explanation only.
    if (questions.length < 2) return _QuietLine(text: l10n.practiceNoQuestions);
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final palette = context.palette;
    final count = questions.length;
    final index = widget.memory.questionIndexOf(widget.explanationId, count);
    final question = questions[index];
    final feedback = widget.memory.answerOf(question.id);
    String letter(int i) => optionLetter(l10n, i);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: tokens.spaceSm,
          runSpacing: tokens.spaceXs,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Semantics(
              container: true,
              header: true,
              child: Text(
                l10n.practiceQuestionsHeader,
                style: theme.textTheme.titleMedium,
              ),
            ),
            Semantics(container: true, child: const AiGeneratedLabel()),
          ],
        ),
        SizedBox(height: tokens.spaceSm),
        // "שאלה 2 מתוך 3" and the question: one stop for screen readers,
        // read out again when "לשאלה הבאה" changes it.
        Semantics(
          key: _questionKey,
          container: true,
          liveRegion: true,
          child: Column(
            // Full width, so the question can start on its own side.
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.practiceQuestionOf(index + 1, count),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: palette.inkSoft,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                isolateLtrRuns(question.question),
                textDirection: contentDirection(context, question.question),
                style: theme.textTheme.titleMedium,
              ),
            ],
          ),
        ),
        SizedBox(height: tokens.spaceSm),
        for (var i = 0; i < question.options.length; i++)
          Padding(
            padding: EdgeInsetsDirectional.only(bottom: tokens.spaceXs),
            child: AnswerOption(
              key: ValueKey('practice.option.${question.id}.$i'),
              letter: letter(i),
              text: question.options[i],
              state: AnswerOptionState.of(i, feedback),
              onTap: feedback != null || _answering
                  ? null
                  : () => unawaited(_answer(question, i)),
            ),
          ),
        if (feedback != null) ...[
          SizedBox(height: tokens.spaceXs),
          AnswerFeedbackLine(
            correct: feedback.isCorrect,
            message: [
              if (_answeredBefore.contains(question.id))
                l10n.practiceAnsweredBefore,
              if (feedback.isCorrect)
                l10n.practiceFeedbackCorrect
              else
                l10n.practiceFeedbackWrong(
                  letter(feedback.correct),
                  isolateLtrRuns(question.options[feedback.correct]),
                ),
            ].join(' '),
          ),
          SizedBox(height: tokens.spaceSm),
          if (index < count - 1)
            Center(
              child: AheadSecondaryButton(
                key: const ValueKey('practice.next'),
                label: l10n.practiceNextQuestion,
                onPressed: () => _goTo(index + 1),
              ),
            )
          else
            PracticeScore(
              correct: questions
                  .where(
                    (q) => widget.memory.answerOf(q.id)?.isCorrect ?? false,
                  )
                  .length,
              total: count,
            ),
        ],
      ],
    );
  }
}

/// The letter of option [index]: א, ב, ג, ד (A, B, C, D in English).
String optionLetter(AppLocalizations l10n, int index) {
  final letters = l10n.practiceOptionLetters;
  return index < letters.length ? letters[index] : '${index + 1}';
}

/// How an option looks before and after the answer. Color is never the only
/// sign: the correct option gets ✓ and "התשובה הנכונה", a wrong choice gets ✗
/// and "הבחירה שלך".
enum AnswerOptionState {
  /// Not answered yet: every option can be chosen.
  open,

  /// The student chose it, and it is correct.
  chosenCorrect,

  /// The correct option, which the student didn't choose.
  correct,

  /// The student chose it, and it is wrong.
  chosenWrong,

  /// Neither chosen nor correct.
  other;

  static AnswerOptionState of(int index, AnswerFeedback? feedback) {
    if (feedback == null) return open;
    final chosen = feedback.chosen == index;
    if (feedback.correct == index) return chosen ? chosenCorrect : correct;
    return chosen ? chosenWrong : other;
  }
}

/// One answer option: its letter, its text and, after the answer, what it was.
///
/// The letter always shows, so "התשובה הנכונה היא ג" points at a letter on
/// screen; after the answer, ✓ or ✗ joins it at the end of the option.
class AnswerOption extends StatelessWidget {
  const AnswerOption({
    required this.letter,
    required this.text,
    required this.state,
    required this.onTap,
    super.key,
  });

  final String letter;
  final String text;
  final AnswerOptionState state;

  /// Null once the question is answered (or while an answer is on its way).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final palette = context.palette;
    final (background, foreground, border) = switch (state) {
      AnswerOptionState.chosenCorrect ||
      AnswerOptionState.correct => (palette.sage, palette.onSage, palette.sage),
      AnswerOptionState.chosenWrong => (
        palette.blush,
        palette.onBlush,
        palette.blush,
      ),
      AnswerOptionState.open => (palette.paper, palette.ink, palette.hairline),
      AnswerOptionState.other => (
        palette.paper,
        palette.inkSoft,
        palette.hairline,
      ),
    };
    final note = switch (state) {
      AnswerOptionState.chosenCorrect =>
        '${l10n.practiceYourChoice} · ${l10n.practiceCorrectAnswer}',
      AnswerOptionState.correct => l10n.practiceCorrectAnswer,
      AnswerOptionState.chosenWrong => l10n.practiceYourChoice,
      AnswerOptionState.open || AnswerOptionState.other => null,
    };
    final resultIcon = switch (state) {
      AnswerOptionState.chosenCorrect ||
      AnswerOptionState.correct => AheadIcons.done,
      AnswerOptionState.chosenWrong => CupertinoIcons.xmark_circle_fill,
      AnswerOptionState.open || AnswerOptionState.other => null,
    };
    // The text keeps its own direction (O(k) reads left to right in Hebrew)
    // but stays beside the letter, at the start of the row.
    final besideLetter = Directionality.of(context) == TextDirection.rtl
        ? TextAlign.right
        : TextAlign.left;
    final shape = aheadShape(tokens.radiusMd);
    return Semantics(
      container: true,
      button: onTap != null,
      label: [l10n.practiceOptionSemantics(letter, text), ?note].join('. '),
      onTap: onTap,
      excludeSemantics: true,
      child: Material(
        color: background,
        shape: shape.copyWith(side: BorderSide(color: border)),
        child: InkWell(
          onTap: onTap,
          customBorder: shape,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: tokens.spaceMd,
                vertical: tokens.spaceSm,
              ),
              child: Row(
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 24),
                    child: Center(
                      child: Text(
                        letter,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: foreground,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(width: tokens.spaceSm + 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isolateLtrRuns(text),
                          textDirection: contentDirection(context, text),
                          textAlign: besideLetter,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: foreground,
                          ),
                        ),
                        if (note != null)
                          Text(
                            note,
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: foreground,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (resultIcon != null) ...[
                    SizedBox(width: tokens.spaceSm),
                    Icon(resultIcon, color: foreground, size: 22),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// "נכון!" or "לא נכון. התשובה הנכונה היא …", read out by screen readers as
/// soon as it appears (a live region), with ✓ or ✗ beside it.
class AnswerFeedbackLine extends StatelessWidget {
  const AnswerFeedbackLine({
    required this.correct,
    required this.message,
    super.key,
  });

  final bool correct;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final palette = context.palette;
    return Semantics(
      container: true,
      liveRegion: true,
      label: message,
      excludeSemantics: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            correct ? AheadIcons.done : CupertinoIcons.xmark_circle_fill,
            color: correct ? palette.onSage : palette.onBlush,
            size: 24,
          ),
          SizedBox(width: tokens.spaceSm),
          Expanded(child: Text(message, style: theme.textTheme.titleSmall)),
        ],
      ),
    );
  }
}

/// "ענית נכון על 2 מתוך 3", after the last question.
class PracticeScore extends StatelessWidget {
  const PracticeScore({required this.correct, required this.total, super.key});

  final int correct;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Semantics(
      container: true,
      child: AheadSurface(
        tone: AheadTone.sage,
        radius: tokens.radiusMd,
        child: Padding(
          padding: EdgeInsetsDirectional.all(tokens.spaceMd),
          child: Text(
            l10n.practiceScore(correct, total),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              color: context.palette.onSage,
            ),
          ),
        ),
      ),
    );
  }
}

/// A card in the S-9 list.
class _ItemCard extends StatelessWidget {
  const _ItemCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return AheadSurface(
      radius: tokens.radiusLg,
      child: Padding(
        padding: EdgeInsetsDirectional.all(tokens.spaceMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}

/// "שקופית 12" and when it was marked, beside a status icon.
class _ItemHeader extends StatelessWidget {
  const _ItemHeader({
    required this.mark,
    required this.icon,
    required this.tone,
  });

  final ConfusionMark mark;
  final IconData icon;
  final AheadTone tone;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Row(
      children: [
        AheadIconTile(icon: icon, tone: tone),
        SizedBox(width: tokens.spaceSm + 4),
        Expanded(
          // One heading for screen readers: the slide and when it was marked.
          child: Semantics(
            container: true,
            header: true,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.practiceSlideTitle(mark.slide),
                  style: theme.textTheme.titleMedium,
                ),
                Text(
                  l10n.practiceMarkedAt(
                    ltrIsolate(formatTime24(mark.markedAt)),
                  ),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: context.palette.inkSoft,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// The title and line of a card that has no explanation (yet).
class _StatusText extends StatelessWidget {
  const _StatusText({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Padding(
      padding: EdgeInsetsDirectional.only(top: tokens.spaceSm),
      // One stop for screen readers: what happened, and what comes next.
      child: Semantics(
        container: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: theme.textTheme.titleSmall),
            const SizedBox(height: 2),
            Text(
              body,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: context.palette.inkSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A quiet line of text in a card, with an optional action.
class _QuietLine extends StatelessWidget {
  const _QuietLine({required this.text, this.actionLabel, this.onAction});

  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final actionLabel = this.actionLabel;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          container: true,
          child: Text(
            text,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: context.palette.inkSoft,
            ),
          ),
        ),
        if (actionLabel != null)
          TextButton(onPressed: onAction, child: Text(actionLabel)),
      ],
    );
  }
}
