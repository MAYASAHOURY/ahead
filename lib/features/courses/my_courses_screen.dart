import 'package:flutter/material.dart';

import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/courses/courses_format.dart';
import 'package:ahead/core/l10n/generated/app_localizations.dart';

/// "הקורסים שלי": the courses imported from Moodle (FR-2, PRD M2 US-M2-3).
class MyCoursesScreen extends StatefulWidget {
  const MyCoursesScreen({
    required this.courses,
    required this.onConnect,
    required this.onOpenCourse,
    super.key,
  });

  final CoursesRepository courses;
  final VoidCallback onConnect;
  final ValueChanged<String> onOpenCourse;

  @override
  State<MyCoursesScreen> createState() => _MyCoursesScreenState();
}

class _MyCoursesScreenState extends State<MyCoursesScreen> {
  late Stream<Snapshot<List<Course>>> _stream = widget.courses.watchMyCourses();

  void _retry() => setState(() => _stream = widget.courses.watchMyCourses());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).coursesMyCoursesTitle),
      ),
      body: SafeArea(
        child: StreamBuilder<Snapshot<List<Course>>>(
          stream: _stream,
          builder: (context, snap) => switch (snap.data ?? const Loading()) {
            Loading() => const AheadLoadingState(),
            Empty() => AheadEmptyState(
              icon: Icons.link_off,
              emoji: '📚',
              title: AppLocalizations.of(context).coursesNotConnectedTitle,
              message: AppLocalizations.of(context).coursesNotConnectedMessage,
              actionLabel: AppLocalizations.of(context).coursesConnectAction,
              onAction: widget.onConnect,
            ),
            Failed(:final error) => AheadErrorState(
              message: coursesErrorText(
                AppLocalizations.of(context),
                error.kind,
              ),
              onRetry: _retry,
            ),
            Ready(:final data, :final sync) => _list(context, data, sync),
          },
        ),
      ),
    );
  }

  Widget _list(BuildContext context, List<Course> courses, SyncInfo sync) {
    final tokens = context.tokens;
    final palette = context.palette;
    // Each course gets its own pastel, in a fixed order, so it is easy to
    // recognise; the colour carries no data.
    const tones = [
      AheadTone.powder,
      AheadTone.blush,
      AheadTone.sage,
      AheadTone.butter,
      AheadTone.lilac,
    ];
    return ListView(
      padding: EdgeInsetsDirectional.symmetric(vertical: tokens.spaceSm),
      children: [
        if (sync.isOffline) AheadOfflineBanner(lastUpdated: sync.lastUpdated),
        for (final (i, c) in courses.indexed)
          Padding(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: tokens.spaceMd,
              vertical: tokens.spaceXs + 2,
            ),
            child: Material(
              color: palette.tone(tones[i % tones.length]).background,
              borderRadius: BorderRadius.circular(tokens.radiusLg),
              clipBehavior: Clip.antiAlias,
              child: Padding(
                padding: EdgeInsetsDirectional.symmetric(
                  vertical: tokens.spaceSm,
                ),
                child: AheadListTile(
                  leadingIcon: Icons.school_outlined,
                  title: c.name,
                  onTap: () => widget.onOpenCourse(c.id),
                ),
              ),
            ),
          ),
        Padding(
          padding: EdgeInsetsDirectional.all(tokens.spaceMd),
          child: AheadSecondaryButton(
            label: AppLocalizations.of(context).coursesAddCourses,
            icon: Icons.add,
            onPressed: widget.onConnect,
          ),
        ),
      ],
    );
  }
}
