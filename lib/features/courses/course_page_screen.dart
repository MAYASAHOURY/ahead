import 'package:flutter/material.dart';

import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/courses/courses_format.dart';
import 'package:ahead/core/l10n/generated/app_localizations.dart';

/// S-4 course page: lectures, materials and the course's assignments (FR-19,
/// PRD M2 US-M2-3). Only for courses the student imported (NFR-5).
class CoursePageScreen extends StatefulWidget {
  const CoursePageScreen({
    required this.courses,
    required this.courseId,
    this.onOpenLecture,
    super.key,
  });

  final CoursesRepository courses;
  final String courseId;

  /// Opens a lecture's summary (D3) by lecture id. Null: lectures are text.
  final ValueChanged<String>? onOpenLecture;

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
            : AppLocalizations.of(context).coursesCoursePageTitle;
        return AheadScaffold(
          title: title,
          glow: AheadTone.powder,
          body: switch (snapshot) {
            Loading() => const AheadLoadingState(),
            Empty() ||
            Failed(
              error: DomainError(kind: DomainErrorKind.notFound),
            ) => AheadEmptyState(
              icon: AheadIcons.notFound,
              title: AppLocalizations.of(context).coursesCourseNotFoundTitle,
              message: AppLocalizations.of(
                context,
              ).coursesCourseNotFoundMessage,
            ),
            Failed(:final error) => AheadErrorState(
              message: coursesErrorText(
                AppLocalizations.of(context),
                error.kind,
              ),
              onRetry: _retry,
            ),
            Ready(:final data, :final sync) => _page(context, data, sync),
          },
        );
      },
    );
  }

  Widget _page(BuildContext context, CoursePage page, SyncInfo sync) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final onOpenLecture = widget.onOpenLecture;
    Widget none(String text) => Padding(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: tokens.spaceMd,
        vertical: tokens.spaceXs,
      ),
      child: Text(text, style: theme.textTheme.bodyMedium),
    );
    return ListView(
      padding: EdgeInsetsDirectional.only(bottom: context.scrollEnd),
      children: [
        if (sync.isOffline) AheadOfflineBanner(lastUpdated: sync.lastUpdated),
        AheadSection(
          title: AppLocalizations.of(context).coursesLecturesHeader,
          children: [
            if (page.lectures.isEmpty)
              none(AppLocalizations.of(context).coursesNoLectures),
            AheadGroup(
              children: [
                for (final l in page.lectures)
                  AheadListTile(
                    leading: AheadDateTile(
                      date: l.start,
                      tone: AheadTone.blush,
                    ),
                    title: AppLocalizations.of(
                      context,
                    ).coursesLectureTitle(l.number, l.topic),
                    subtitle: formatDateTime(context, l.start),
                    onTap: onOpenLecture == null
                        ? null
                        : () => onOpenLecture(l.id),
                  ),
              ],
            ),
          ],
        ),
        AheadSection(
          title: AppLocalizations.of(context).coursesMaterialsHeader,
          children: [
            if (page.materials.isEmpty)
              none(AppLocalizations.of(context).coursesNoMaterials),
            AheadGroup(
              children: [
                for (final m in page.materials)
                  AheadListTile(
                    leadingIcon: AheadIcons.material,
                    tone: AheadTone.powder,
                    title: m.title,
                    subtitle: AppLocalizations.of(
                      context,
                    ).coursesUpdatedOn(formatDate(context, m.updatedAt)),
                  ),
              ],
            ),
          ],
        ),
        AheadSection(
          title: AppLocalizations.of(context).coursesAssignmentsHeader,
          children: [
            if (page.assignments.isEmpty)
              none(AppLocalizations.of(context).coursesNoAssignments),
            AheadGroup(
              children: [
                for (final a in page.assignments)
                  AheadListTile(
                    leading: AheadDateTile(
                      date: a.assignment.dueAt,
                      tone: a.submitted ? AheadTone.sage : AheadTone.butter,
                    ),
                    title: a.assignment.title,
                    subtitle: a.submitted
                        ? '${AppLocalizations.of(context).coursesDueOn(formatDateTime(context, a.assignment.dueAt))} · ${AppLocalizations.of(context).coursesSubmitted}'
                        : AppLocalizations.of(context).coursesDueOn(
                            formatDateTime(context, a.assignment.dueAt),
                          ),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
