import 'package:flutter/material.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/my_day/my_day_sections.dart';

/// S-2 "היום שלי" (FR-4, FR-5 refresh, US-2, US-6 banner; PRD D1).
///
/// Order is fixed: next lecture → today → this week (PRD D1 §14). Every
/// [Snapshot] case is handled: loading, ready (fresh or offline/cached),
/// failed with retry. The contract never sends [Empty] for My Day.
class MyDayScreen extends StatefulWidget {
  const MyDayScreen({
    required this.repository,
    required this.onOpenSummary,
    required this.onOpenAssignments,
    required this.onOpenNotifications,
    super.key,
  });

  final MyDayRepository repository;

  /// Opens the summary of [lecture] (D3).
  final ValueChanged<Lecture> onOpenSummary;

  /// Opens the assignments screen (D2).
  final VoidCallback onOpenAssignments;

  /// Opens the notifications screen (S-6).
  final VoidCallback onOpenNotifications;

  @override
  State<MyDayScreen> createState() => _MyDayScreenState();
}

class _MyDayScreenState extends State<MyDayScreen> {
  late Stream<Snapshot<MyDay>> _stream = widget.repository.watchMyDay();

  void _retry() => setState(() => _stream = widget.repository.watchMyDay());

  @override
  void didUpdateWidget(MyDayScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.repository, widget.repository)) {
      _stream = widget.repository.watchMyDay();
    }
  }

  Future<void> _refresh() async {
    final result = await widget.repository.refresh();
    if (!mounted || result is! Err<void>) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context).myDayRefreshFailed),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Snapshot<MyDay>>(
      stream: _stream,
      builder: (context, snap) {
        final snapshot = snap.data ?? const Loading<MyDay>();
        final unread = snapshot is Ready<MyDay>
            ? snapshot.data.newNotifications.length
            : 0;
        return Scaffold(
          appBar: AppBar(
            title: Text(AppLocalizations.of(context).screenMyDay),
            actions: [_bell(context, unread)],
          ),
          body: SafeArea(
            child: switch (snapshot) {
              Loading() => const AheadLoadingState(),
              Failed() => AheadErrorState(onRetry: _retry),
              // Not sent by the contract (v0.2); handled so the switch is
              // total and the screen is never blank.
              Empty() => AheadEmptyState(
                icon: Icons.event_available,
                title: AppLocalizations.of(context).myDayNoLecturesToday,
              ),
              Ready(:final data, :final sync) => RefreshIndicator(
                onRefresh: _refresh,
                child: _content(context, data, sync),
              ),
            },
          ),
        );
      },
    );
  }

  Widget _bell(BuildContext context, int unread) {
    return IconButton(
      tooltip: AppLocalizations.of(context).myDayNotifications(unread),
      onPressed: widget.onOpenNotifications,
      icon: ExcludeSemantics(
        child: Badge(
          isLabelVisible: unread > 0,
          label: Text('$unread'),
          child: const Icon(Icons.notifications_outlined),
        ),
      ),
    );
  }

  Widget _content(BuildContext context, MyDay day, SyncInfo sync) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.tokens;
    final next = day.nextLecture;
    return ListView(
      // Pull-to-refresh must work even when the content is short.
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsetsDirectional.only(bottom: tokens.spaceLg),
      children: [
        if (sync.isOffline) AheadOfflineBanner(lastUpdated: sync.lastUpdated),
        if (!day.notificationsEnabled) const NotificationsOffBanner(),
        if (next != null) ...[
          AheadSectionHeader(emoji: '🎯', title: l10n.myDayNextLectureHeader),
          Padding(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: tokens.spaceMd,
            ),
            child: NextLectureCard(
              card: next,
              today: day.date,
              onTap: () => widget.onOpenSummary(next.lecture),
            ),
          ),
        ],
        AheadSectionHeader(emoji: '📅', title: l10n.myDayTodayHeader),
        if (day.todayLectures.isEmpty)
          NoLecturesMessage(next: day.nextAssignment)
        else
          AheadGroup(
            children: [
              for (final card in day.todayLectures)
                TodayLectureTile(
                  card: card,
                  onTap: () => widget.onOpenSummary(card.lecture),
                ),
            ],
          ),
        AheadSectionHeader(
          emoji: '📝',
          title: l10n.myDayWeekHeader,
          actionLabel: l10n.myDayAllAssignments,
          onAction: widget.onOpenAssignments,
        ),
        if (day.upcomingAssignments.isEmpty)
          Padding(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: tokens.spaceMd,
              vertical: tokens.spaceSm,
            ),
            child: AheadCard(
              tone: AheadTone.sage,
              child: Row(
                children: [
                  const AheadEmoji('✨', size: 22),
                  SizedBox(width: tokens.spaceMd),
                  Expanded(
                    child: Text(
                      l10n.myDayNothingDueThisWeek,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                ],
              ),
            ),
          )
        else
          AheadGroup(
            children: [
              for (final item in day.upcomingAssignments)
                AssignmentTile(
                  item: item,
                  today: day.date,
                  onTap: widget.onOpenAssignments,
                ),
            ],
          ),
      ],
    );
  }
}
