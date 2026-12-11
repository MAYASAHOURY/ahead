import 'package:flutter/material.dart';

import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/courses/courses_format.dart';
import 'package:ahead/features/courses/courses_strings.dart';

/// S-4 course page: lectures, materials and the course's assignments (FR-19,
/// PRD M2 US-M2-3). Only for courses the student imported (NFR-5).
class CoursePageScreen extends StatefulWidget {
  const CoursePageScreen({
    required this.courses,
    required this.courseId,
    super.key,
  });

  final CoursesRepository courses;
  final String courseId;

  @override
  State<CoursePageScreen> createState() => _CoursePageScreenState();
}

class _CoursePageScreenState extends State<CoursePageScreen> {
  late Stream<Snapshot<CoursePage>> _stream = widget.courses.watchCoursePage(
    widget.courseId,
  );

  void _retry() =>
      setState(() => _stream = widget.courses.watchCoursePage(widget.courseId));

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Snapshot<CoursePage>>(
      stream: _stream,
      builder: (context, snap) {
        final snapshot = snap.data ?? const Loading<CoursePage>();
        final title = snapshot is Ready<CoursePage>
            ? snapshot.data.course.name
            : CoursesStrings.coursePageTitle;
        return Scaffold(
          appBar: AppBar(title: Text(title)),
          body: SafeArea(
            child: switch (snapshot) {
              Loading() => const AheadLoadingState(),
              Empty() ||
              Failed(
                error: DomainError(kind: DomainErrorKind.notFound),
              ) => const AheadEmptyState(
                icon: Icons.search_off,
                title: CoursesStrings.courseNotFoundTitle,
                message: CoursesStrings.courseNotFoundMessage,
              ),
              Failed(:final error) => AheadErrorState(
                message: coursesErrorText(error.kind),
                onRetry: _retry,
              ),
              Ready(:final data, :final sync) => _page(context, data, sync),
            },
          ),
        );
      },
    );
  }

  Widget _page(BuildContext context, CoursePage page, SyncInfo sync) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    Widget none(String text) => Padding(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: tokens.spaceMd,
        vertical: tokens.spaceXs,
      ),
      child: Text(text, style: theme.textTheme.bodyMedium),
    );
    return ListView(
      padding: EdgeInsetsDirectional.only(bottom: tokens.spaceLg),
      children: [
        if (sync.isOffline) AheadOfflineBanner(lastUpdated: sync.lastUpdated),
        const AheadSectionHeader(title: CoursesStrings.lecturesHeader),
        if (page.lectures.isEmpty) none(CoursesStrings.noLectures),
        for (final l in page.lectures)
          AheadListTile(
            leadingIcon: Icons.co_present_outlined,
            title: CoursesStrings.lectureTitle(l.number, l.topic),
            subtitle: formatDateTime(context, l.start),
          ),
        const AheadSectionHeader(title: CoursesStrings.materialsHeader),
        if (page.materials.isEmpty) none(CoursesStrings.noMaterials),
        for (final m in page.materials)
          AheadListTile(
            leadingIcon: Icons.description_outlined,
            title: m.title,
            subtitle: CoursesStrings.updatedOn(
              formatDate(context, m.updatedAt),
            ),
          ),
        const AheadSectionHeader(title: CoursesStrings.assignmentsHeader),
        if (page.assignments.isEmpty) none(CoursesStrings.noAssignments),
        for (final a in page.assignments)
          AheadListTile(
            leadingIcon: a.submitted
                ? Icons.check_circle_outline
                : Icons.assignment_outlined,
            title: a.assignment.title,
            subtitle: a.submitted
                ? '${CoursesStrings.dueOn(formatDateTime(context, a.assignment.dueAt))} · ${CoursesStrings.submitted}'
                : CoursesStrings.dueOn(
                    formatDateTime(context, a.assignment.dueAt),
                  ),
          ),
      ],
    );
  }
}
