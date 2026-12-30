import 'package:flutter/material.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/auth/widgets/demo_mode_notice.dart';
import 'package:ahead/features/practice/practice_memory.dart';
import 'package:ahead/features/practice/practice_sections.dart';

/// S-9 "הסבר ותרגול" (FR-10, FR-11, FR-18, US-5; PRD §10).
///
/// One item per "לא הבנתי" mark in the lecture, by slide: an explanation
/// being prepared, one that failed (try again, or the lecture's materials),
/// or a ready explanation with its 👍/👎 and practice questions, one at a
/// time, with feedback right after each choice. The correct answer comes
/// only from the repository's feedback, so it is never shown before a
/// choice. Explanations and questions carry the AI label and, in the demo,
/// a "demo content" label (they are written by hand there).
///
/// Every [Snapshot] is handled: loading, ready (fresh or offline), empty (no
/// marks: the course page instead, US-5) and failed. A lecture that isn't
/// the student's shows "not found" and nothing about it (NFR-5).
class PracticeScreen extends StatefulWidget {
  const PracticeScreen({
    required this.lectureId,
    required this.practice,
    required this.lectures,
    required this.courses,
    required this.onOpenCourse,
    required this.onOpenMaterials,
    this.memory,
    super.key,
  });

  final String lectureId;
  final PracticeRepository practice;

  /// The lecture's number and topic, and its course for the empty state.
  final LecturesRepository lectures;

  /// For the course name in the header (`watchMyCourses`), as in D3.
  final CoursesRepository courses;

  /// Opens the course page (S-4) of the given course id: where to go when
  /// nothing was marked (US-5).
  final ValueChanged<String> onOpenCourse;

  /// Opens the lecture's original materials (S-7), from a failed
  /// explanation.
  final VoidCallback onOpenMaterials;

  /// Answers given in this app session. Defaults to one of this screen's own.
  final PracticeMemory? memory;

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  late Stream<Snapshot<Lecture>> _lecture;
  late Stream<Snapshot<List<ExplanationItem>>> _items;
  late Stream<Snapshot<List<Course>>> _courses;
  final PracticeMemory _ownMemory = PracticeMemory();

  PracticeMemory get _memory => widget.memory ?? _ownMemory;

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  @override
  void didUpdateWidget(PracticeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lectureId != widget.lectureId ||
        !identical(oldWidget.practice, widget.practice) ||
        !identical(oldWidget.lectures, widget.lectures) ||
        !identical(oldWidget.courses, widget.courses)) {
      _subscribe();
    }
  }

  void _subscribe() {
    _lecture = widget.lectures.watchLecture(widget.lectureId);
    _items = widget.practice.watchExplanations(widget.lectureId);
    _courses = widget.courses.watchMyCourses();
  }

  void _retry() => setState(_subscribe);

  @override
  Widget build(BuildContext context) {
    // This screen's own snackbar host: its messages must not follow the
    // student to another screen (as in D2 and S-8).
    return ScaffoldMessenger(
      child: AheadScaffold(
        title: AppLocalizations.of(context).screenPractice,
        glow: AheadTone.lilac,
        // Every subscription lives here, with the screen, not in an item of
        // the lazy list below: an item is rebuilt when it scrolls back into
        // view, and a stream can be listened to only once.
        body: StreamBuilder<Snapshot<Lecture>>(
          stream: _lecture,
          builder: (context, lecture) =>
              StreamBuilder<Snapshot<List<ExplanationItem>>>(
                stream: _items,
                builder: (context, items) =>
                    StreamBuilder<Snapshot<List<Course>>>(
                      stream: _courses,
                      builder: (context, courses) => _body(
                        context,
                        lecture.data,
                        items.data,
                        courses.data,
                      ),
                    ),
              ),
        ),
      ),
    );
  }

  Widget _body(
    BuildContext context,
    Snapshot<Lecture>? lecture,
    Snapshot<List<ExplanationItem>>? items,
    Snapshot<List<Course>>? courses,
  ) {
    final l10n = AppLocalizations.of(context);
    if (lecture
        case Failed(error: DomainError(kind: DomainErrorKind.notFound)) ||
            Empty()) {
      return AheadEmptyState(
        icon: AheadIcons.notFound,
        title: l10n.practiceNotFoundTitle,
        message: l10n.practiceNotFoundBody,
      );
    }
    final shown = switch (lecture) {
      Ready(:final data) => data,
      _ => null,
    };
    // The lecture's course, when it is one of the student's courses.
    final course = switch (courses) {
      Ready(data: final list) when shown != null =>
        list.where((c) => c.id == shown.courseId).firstOrNull,
      _ => null,
    };
    return switch (items) {
      null || Loading() => const AheadLoadingState(),
      Failed() => AheadErrorState(onRetry: _retry),
      // US-5: no marks → general practice on the course page. The way there
      // is offered only for a course the student has (else it isn't found).
      Empty() => AheadEmptyState(
        emoji: '✨',
        title: l10n.practiceEmptyTitle,
        message: l10n.practiceEmptyBody,
        actionLabel: course == null ? null : l10n.practiceOpenCourse,
        onAction: course == null ? null : () => widget.onOpenCourse(course.id),
      ),
      Ready(:final data, :final sync) => _list(
        context,
        shown,
        course?.name,
        data,
        sync,
      ),
    };
  }

  Widget _list(
    BuildContext context,
    Lecture? lecture,
    String? courseName,
    List<ExplanationItem> items,
    SyncInfo sync,
  ) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.tokens;
    final side = EdgeInsetsDirectional.symmetric(horizontal: tokens.spaceMd);
    return ListView(
      padding: EdgeInsetsDirectional.only(bottom: context.scrollEnd),
      children: [
        if (sync.isOffline) AheadOfflineBanner(lastUpdated: sync.lastUpdated),
        if (lecture != null)
          Padding(
            padding: side.add(EdgeInsetsDirectional.only(top: tokens.spaceSm)),
            child: PracticeHeader(
              lecture: lecture,
              courseName: courseName,
              markCount: items.length,
            ),
          ),
        for (final item in items)
          _KeepAlive(
            key: ValueKey('practice.explanation.${item.mark.id}'),
            child: Padding(
              padding: side.add(
                EdgeInsetsDirectional.only(top: tokens.spaceMd),
              ),
              child: switch (item) {
                ExplanationItem(
                  status: ExplanationStatus.ready,
                  explanation: final explanation?,
                ) =>
                  ExplanationCard(
                    mark: item.mark,
                    explanation: explanation,
                    repository: widget.practice,
                    memory: _memory,
                  ),
                ExplanationItem(status: ExplanationStatus.failed) =>
                  FailedExplanationCard(
                    mark: item.mark,
                    repository: widget.practice,
                    onOpenMaterials: widget.onOpenMaterials,
                  ),
                // Preparing (or "ready" without its text yet).
                _ => PreparingExplanationCard(mark: item.mark),
              },
            ),
          ),
        Padding(
          padding: side.add(EdgeInsetsDirectional.only(top: tokens.spaceLg)),
          child: DemoModeNotice(body: l10n.practiceDemoBody),
        ),
      ],
    );
  }
}

/// Keeps an item of the lazy list alive when it scrolls out of view, so the
/// question the student is on, a rating or an answer on its way, and the
/// questions already loaded stay as they were.
class _KeepAlive extends StatefulWidget {
  const _KeepAlive({required this.child, super.key});

  final Widget child;

  @override
  State<_KeepAlive> createState() => _KeepAliveState();
}

class _KeepAliveState extends State<_KeepAlive>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return widget.child;
  }
}
