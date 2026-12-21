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
    return AheadScaffold(
      title: AppLocalizations.of(context).coursesMyCoursesTitle,
      large: true,
      glow: AheadTone.powder,
      body: StreamBuilder<Snapshot<List<Course>>>(
        stream: _stream,
        builder: (context, snap) => switch (snap.data ?? const Loading()) {
          Loading() => const AheadLoadingState(),
          Empty() => AheadEmptyState(
            emoji: '📚',
            title: AppLocalizations.of(context).coursesNotConnectedTitle,
            message: AppLocalizations.of(context).coursesNotConnectedMessage,
            actionLabel: AppLocalizations.of(context).coursesConnectAction,
            onAction: widget.onConnect,
          ),
          Failed(:final error) => AheadErrorState(
            message: coursesErrorText(AppLocalizations.of(context), error.kind),
            onRetry: _retry,
          ),
          Ready(:final data, :final sync) => _list(context, data, sync),
        },
      ),
    );
  }

  Widget _list(BuildContext context, List<Course> courses, SyncInfo sync) {
    final tokens = context.tokens;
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
      padding: EdgeInsetsDirectional.only(bottom: context.scrollEnd),
      children: [
        if (sync.isOffline) AheadOfflineBanner(lastUpdated: sync.lastUpdated),
        for (final (i, c) in courses.indexed)
          AheadEntrance(
            order: i,
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: tokens.spaceMd,
                vertical: 6,
              ),
              child: AheadPressable(
                scale: 0.98,
                child: AheadSurface(
                  tone: tones[i % tones.length],
                  child: Padding(
                    padding: const EdgeInsetsDirectional.symmetric(
                      vertical: 14,
                    ),
                    child: AheadListTile(
                      leading: _Monogram(
                        name: c.name,
                        tone: tones[i % tones.length],
                      ),
                      title: c.name,
                      onTap: () => widget.onOpenCourse(c.id),
                    ),
                  ),
                ),
              ),
            ),
          ),
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 18, 16, 0),
          child: AheadSecondaryButton(
            label: AppLocalizations.of(context).coursesAddCourses,
            icon: AheadIcons.add,
            onPressed: widget.onConnect,
          ),
        ),
      ],
    );
  }
}

/// The course's first letter on a frosted tile, so each course is easy to
/// spot. Decorative: the name is right beside it.
class _Monogram extends StatelessWidget {
  const _Monogram({required this.name, required this.tone});

  final String name;
  final AheadTone tone;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: MediaQuery.withNoTextScaling(
      child: Container(
        width: 54,
        height: 54,
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          shape: aheadShape(18),
          color: Colors.white.withValues(alpha: 0.75),
        ),
        child: Text(
          name.characters.firstOrNull ?? '',
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            height: 1.1,
            color: context.palette.tone(tone).foreground,
          ),
        ),
      ),
    ),
  );
}
