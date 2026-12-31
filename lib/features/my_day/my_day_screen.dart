import 'dart:async';

import 'package:flutter/material.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_theme.dart';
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
    this.notifications,
    this.lectureMode,
    this.onOpenLectureMode,
    super.key,
  });

  final MyDayRepository repository;

  /// The lecture happening now (FR-8). With [onOpenLectureMode], a live
  /// lecture adds an entry to lecture mode above the next lecture (S-8,
  /// NFR-12). Null: no entry.
  final LectureModeRepository? lectureMode;

  /// Opens lecture mode (S-8).
  final VoidCallback? onOpenLectureMode;

  /// Opens the summary of [lecture] (D3).
  final ValueChanged<Lecture> onOpenSummary;

  /// Opens the assignments screen (D2).
  final VoidCallback onOpenAssignments;

  /// Opens the notifications screen (S-6).
  final VoidCallback onOpenNotifications;

  /// The bell's badge counts unread notifications from here, so it updates
  /// the moment one is read on S-6 or a new one arrives (FR-14). Null: the
  /// count in [MyDay.newNotifications].
  final NotificationsRepository? notifications;

  @override
  State<MyDayScreen> createState() => _MyDayScreenState();
}

class _MyDayScreenState extends State<MyDayScreen> {
  late Stream<Snapshot<MyDay>> _stream = widget.repository.watchMyDay();
  late Stream<Snapshot<LiveLecture>>? _live = widget.lectureMode
      ?.watchLiveLecture();

  /// Unread notifications, from [MyDayScreen.notifications]; null until the
  /// first count arrives.
  StreamSubscription<int>? _unreadCount;
  int? _unread;

  void _retry() => setState(() => _stream = widget.repository.watchMyDay());

  @override
  void initState() {
    super.initState();
    _listenToUnread();
  }

  @override
  void didUpdateWidget(MyDayScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.repository, widget.repository)) {
      _stream = widget.repository.watchMyDay();
    }
    if (!identical(oldWidget.lectureMode, widget.lectureMode)) {
      _live = widget.lectureMode?.watchLiveLecture();
    }
    if (!identical(oldWidget.notifications, widget.notifications)) {
      _listenToUnread();
    }
  }

  @override
  void dispose() {
    unawaited(_unreadCount?.cancel());
    super.dispose();
  }

  void _listenToUnread() {
    unawaited(_unreadCount?.cancel());
    _unread = null;
    _unreadCount = widget.notifications?.watchUnreadCount().listen((count) {
      if (mounted) setState(() => _unread = count);
    });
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
    final live = _live;
    if (live == null || widget.onOpenLectureMode == null) {
      return _day(context, null);
    }
    // Always mounted, so the live-lecture stream is listened to once.
    return StreamBuilder<Snapshot<LiveLecture>>(
      stream: live,
      builder: (context, snap) => _day(context, switch (snap.data) {
        Ready(:final data) => data,
        _ => null,
      }),
    );
  }

  /// My Day itself; [live] is the lecture happening now, if any.
  Widget _day(BuildContext context, LiveLecture? live) {
    return StreamBuilder<Snapshot<MyDay>>(
      stream: _stream,
      builder: (context, snap) {
        final snapshot = snap.data ?? const Loading<MyDay>();
        final unread =
            _unread ??
            (snapshot is Ready<MyDay>
                ? snapshot.data.newNotifications.length
                : 0);
        return AheadScaffold(
          title: AppLocalizations.of(context).screenMyDay,
          large: true,
          actions: [_bell(context, unread)],
          body: switch (snapshot) {
            Loading() => const AheadLoadingState(),
            Failed() => AheadErrorState(onRetry: _retry),
            // Not sent by the contract (v0.2); handled so the switch is
            // total and the screen is never blank.
            Empty() => AheadEmptyState(
              emoji: '🌿',
              title: AppLocalizations.of(context).myDayNoLecturesToday,
            ),
            Ready(:final data, :final sync) => RefreshIndicator(
              onRefresh: _refresh,
              child: _content(context, data, sync, live),
            ),
          },
        );
      },
    );
  }

  /// The way to S-6. The tooltip says the count, so the badge itself is
  /// hidden from screen readers; it is shown only while any is unread.
  Widget _bell(BuildContext context, int unread) {
    const icon = AheadBarIcon(icon: AheadIcons.bell);
    return IconButton(
      key: const ValueKey('notifications.open'),
      tooltip: AppLocalizations.of(context).myDayNotifications(unread),
      onPressed: widget.onOpenNotifications,
      icon: ExcludeSemantics(
        child: unread > 0
            ? Badge(
                key: const ValueKey('notifications.badge'),
                label: Text('$unread'),
                offset: const Offset(3, -3),
                child: icon,
              )
            : icon,
      ),
    );
  }

  Widget _content(
    BuildContext context,
    MyDay day,
    SyncInfo sync,
    LiveLecture? live,
  ) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.tokens;
    final next = day.nextLecture;
    final openLectureMode = widget.onOpenLectureMode;
    return ListView(
      // Pull-to-refresh must work even when the content is short.
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsetsDirectional.only(bottom: context.scrollEnd),
      children: [
        if (sync.isOffline) AheadOfflineBanner(lastUpdated: sync.lastUpdated),
        if (!day.notificationsEnabled) const NotificationsOffBanner(),
        // S-8 entry: during a lecture, lecture mode comes first (FR-8).
        if (live != null && openLectureMode != null)
          Padding(
            padding: EdgeInsetsDirectional.only(top: tokens.spaceSm),
            child: LiveLectureEntry(
              key: const ValueKey('my-day.open-lecture-mode'),
              live: live,
              onTap: openLectureMode,
            ),
          ),
        if (next != null) ...[
          AheadSectionHeader(title: l10n.myDayNextLectureHeader),
          AheadEntrance(
            child: Padding(
              padding: EdgeInsetsDirectional.symmetric(
                horizontal: tokens.spaceMd,
              ),
              child: NextLectureCard(
                card: next,
                today: day.date,
                onTap: () => widget.onOpenSummary(next.lecture),
              ),
            ),
          ),
        ],
        AheadSectionHeader(title: l10n.myDayTodayHeader),
        AheadEntrance(
          order: 1,
          child: day.todayLectures.isEmpty
              ? NoLecturesMessage(next: day.nextAssignment)
              : AheadGroup(
                  dividerIndent: TodayLectureTile.textStart,
                  children: [
                    for (final card in day.todayLectures)
                      TodayLectureTile(
                        card: card,
                        onTap: () => widget.onOpenSummary(card.lecture),
                      ),
                  ],
                ),
        ),
        AheadSectionHeader(
          title: l10n.myDayWeekHeader,
          actionLabel: l10n.myDayAllAssignments,
          onAction: widget.onOpenAssignments,
        ),
        AheadEntrance(
          order: 2,
          child: day.upcomingAssignments.isEmpty
              ? const NothingDueMessage()
              : AheadGroup(
                  children: [
                    for (final item in day.upcomingAssignments)
                      AssignmentTile(
                        item: item,
                        today: day.date,
                        onTap: widget.onOpenAssignments,
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}
