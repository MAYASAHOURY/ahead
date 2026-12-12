import 'package:flutter/material.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/lecture_prep/lecture_prep_sections.dart';

/// S-7 "סיכום לפני הרצאה" (FR-7, FR-18, US-3; PRD D3).
///
/// The lecture's header, then the three-part summary or an honest status
/// message (never an invented summary), the 👍/👎 rating, the original
/// materials and the (disabled) lecture-mode button. In Sprint 01 every
/// summary is hand-written demo text and labelled as a sample, not as AI.
class LecturePrepScreen extends StatefulWidget {
  const LecturePrepScreen({
    required this.lectureId,
    required this.lectures,
    required this.courses,
    this.clock,
    this.onBackHome,
    super.key,
  });

  final String lectureId;
  final LecturesRepository lectures;

  /// For the course name in the header (`watchMyCourses`).
  final CoursesRepository courses;

  /// "Now", for "היום" / "מחר". Defaults to [DateTime.now].
  final DateTime Function()? clock;

  /// Shown as the leading button when there is nothing to go back to (the
  /// screen was opened from a deep link).
  final VoidCallback? onBackHome;

  @override
  State<LecturePrepScreen> createState() => _LecturePrepScreenState();
}

class _LecturePrepScreenState extends State<LecturePrepScreen> {
  late Stream<Snapshot<Lecture>> _lecture;
  late Stream<Snapshot<LectureSummary>> _summary;
  late Stream<Snapshot<List<CourseMaterial>>> _materials;
  late Stream<Snapshot<List<Course>>> _courses;

  /// The rating being saved. While set, both rating buttons are disabled, so
  /// a double tap sends one request.
  Rating? _pending;

  /// The last rating saved from this screen, shown until the stream catches
  /// up with it.
  Rating? _saved;

  @override
  void initState() {
    super.initState();
    _subscribe();
  }

  void _subscribe() {
    _lecture = widget.lectures.watchLecture(widget.lectureId);
    _summary = widget.lectures.watchSummary(widget.lectureId);
    _materials = widget.lectures.watchMaterials(widget.lectureId);
    _courses = widget.courses.watchMyCourses();
  }

  void _retry() => setState(_subscribe);

  @override
  void didUpdateWidget(LecturePrepScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lectureId != widget.lectureId ||
        !identical(oldWidget.lectures, widget.lectures) ||
        !identical(oldWidget.courses, widget.courses)) {
      _pending = null;
      _saved = null;
      _subscribe();
    }
  }

  DateTime _now() => (widget.clock ?? DateTime.now)();

  /// Saves [rating]. On failure the previous choice stays and a message says
  /// so (PRD D3 US-D3-3).
  Future<void> _rate(LectureSummary summary, Rating rating) async {
    if (_pending != null) return;
    setState(() => _pending = rating);
    final result = await widget.lectures.rateSummary(summary.id, rating);
    if (!mounted) return;
    setState(() {
      _pending = null;
      if (result is Ok<void>) _saved = rating;
    });
    if (result is Err<void>) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).lecturePrepRateSaveFailed,
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final onBackHome = widget.onBackHome;
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.screenSummary),
        leading: onBackHome == null
            ? null
            : IconButton(
                icon: const Icon(Icons.home_outlined),
                tooltip: l10n.lecturePrepBackHome,
                onPressed: onBackHome,
              ),
      ),
      body: SafeArea(
        child: StreamBuilder<Snapshot<Lecture>>(
          stream: _lecture,
          builder: (context, lectureSnap) =>
              switch (lectureSnap.data ?? const Loading<Lecture>()) {
                Loading() => const AheadLoadingState(),
                Empty() ||
                Failed(
                  error: DomainError(kind: DomainErrorKind.notFound),
                ) => const _NotFound(),
                Failed() => AheadErrorState(onRetry: _retry),
                Ready(data: final lecture) =>
                  StreamBuilder<Snapshot<LectureSummary>>(
                    stream: _summary,
                    builder: (context, summarySnap) =>
                        switch (summarySnap.data ??
                        const Loading<LectureSummary>()) {
                          Loading() => const AheadLoadingState(),
                          Empty() ||
                          Failed(
                            error: DomainError(kind: DomainErrorKind.notFound),
                          ) => const _NotFound(),
                          Failed() => AheadErrorState(onRetry: _retry),
                          Ready(data: final summary, :final sync) => _content(
                            context,
                            lecture,
                            summary,
                            sync,
                          ),
                        },
                  ),
              },
        ),
      ),
    );
  }

  Widget _content(
    BuildContext context,
    Lecture lecture,
    LectureSummary summary,
    SyncInfo sync,
  ) {
    final tokens = context.tokens;
    final readable = summary.isReadable;
    return ListView(
      padding: EdgeInsetsDirectional.only(bottom: tokens.spaceLg),
      children: [
        if (sync.isOffline) AheadOfflineBanner(lastUpdated: sync.lastUpdated),
        StreamBuilder<Snapshot<List<Course>>>(
          stream: _courses,
          builder: (context, snap) => LectureHeader(
            lecture: lecture,
            courseName: switch (snap.data) {
              Ready(:final data) =>
                data.where((c) => c.id == lecture.courseId).firstOrNull?.name,
              _ => null,
            },
            now: _now(),
          ),
        ),
        // "No materials" shows no summary text at all, so no origin label.
        if (summary.status != SummaryStatus.noMaterials)
          Padding(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: tokens.spaceMd,
              vertical: tokens.spaceXs,
            ),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: switch (summary.origin) {
                SummaryOrigin.sample => const SampleSummaryLabel(),
                SummaryOrigin.ai => const AiGeneratedLabel(),
              },
            ),
          ),
        if (summary.status == SummaryStatus.partial) const PartialSummaryNote(),
        if (readable)
          SummaryParts(summary: summary)
        else
          SummaryStatusMessage(status: summary.status),
        if (readable)
          SummaryRating(
            rating: _pending ?? _saved ?? summary.myRating,
            saving: _pending != null,
            onRate: (rating) => _rate(summary, rating),
          ),
        StreamBuilder<Snapshot<List<CourseMaterial>>>(
          stream: _materials,
          builder: (context, snap) => switch (snap.data) {
            Ready(:final data) => MaterialsList(materials: data),
            _ => const SizedBox.shrink(),
          },
        ),
        const LectureModeTeaser(),
      ],
    );
  }
}

/// The lecture isn't there or isn't the student's: nothing about it is shown
/// (NFR-5).
class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AheadEmptyState(
      icon: Icons.search_off_outlined,
      title: l10n.lecturePrepNotFoundTitle,
      message: l10n.lecturePrepNotFoundBody,
    );
  }
}
