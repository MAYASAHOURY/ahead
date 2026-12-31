import 'dart:async';

import 'package:flutter/material.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/auth/widgets/demo_mode_notice.dart';
import 'package:ahead/features/notifications/notifications_sections.dart';

/// S-6 "התראות" (FR-14, FR-15, FR-16, US-5; PRD §10).
///
/// The student's notifications, newest first: each with its type's icon, a
/// title built from the type, the detail line from the data and when it
/// arrived. Unread ones stand out. A tap marks one read and opens what it
/// is about: a lecture's explanations (S-9), a lecture's summary (S-7) or
/// the assignments (D2). "לסמן הכול כנקרא" marks every listed one.
///
/// The demo sends nothing to the phone, so a banner says notifications show
/// in the app only. There is no permission request.
///
/// Every [Snapshot] is handled: loading, ready (fresh or offline), empty
/// and failed.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({
    required this.repository,
    required this.onOpenPractice,
    required this.onOpenSummary,
    required this.onOpenAssignments,
    this.clock,
    super.key,
  });

  final NotificationsRepository repository;

  /// Opens a lecture's explanations and practice (S-9), by lecture id.
  final ValueChanged<String> onOpenPractice;

  /// Opens a lecture's summary (S-7), by lecture id.
  final ValueChanged<String> onOpenSummary;

  /// Opens the assignments (D2), for a reminder or a moved deadline.
  final VoidCallback onOpenAssignments;

  /// For "לפני 5 דקות". Defaults to the device clock.
  final DateTime Function()? clock;

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late Stream<Snapshot<List<AppNotification>>> _items;

  /// This screen's own snackbar host: its messages must not follow the
  /// student to another screen (as in S-8 and S-9).
  final GlobalKey<ScaffoldMessengerState> _messenger = GlobalKey();

  /// Keeps "לפני 5 דקות" true while the screen stays open.
  Timer? _tick;
  bool _markingAll = false;

  DateTime _now() => (widget.clock ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    _subscribe();
    _tick = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void didUpdateWidget(NotificationsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.repository, widget.repository)) _subscribe();
  }

  @override
  void dispose() {
    _tick?.cancel();
    super.dispose();
  }

  void _subscribe() => _items = widget.repository.watchNotifications();

  void _retry() => setState(_subscribe);

  /// Marks [notification] read (if it isn't) and opens its target at once,
  /// without waiting for the repository.
  void _open(AppNotification notification) {
    if (!notification.read) unawaited(_markRead(notification.id));
    final target = notification.targetId;
    if (target == null) return;
    switch (notification.type) {
      case NotificationType.explanationReady:
        widget.onOpenPractice(target);
      case NotificationType.summaryReady:
        widget.onOpenSummary(target);
      case NotificationType.assignmentDue || NotificationType.moodleChange:
        widget.onOpenAssignments();
    }
  }

  Future<void> _markRead(String id) async {
    final result = await widget.repository.markRead(id);
    if (!mounted || result is! Err<void>) return;
    _show(AppLocalizations.of(context).notificationsMarkReadFailed);
  }

  Future<void> _markAllRead() async {
    // One request at a time: a second tap while it runs does nothing.
    if (_markingAll) return;
    setState(() => _markingAll = true);
    final result = await widget.repository.markAllRead();
    if (!mounted) return;
    setState(() => _markingAll = false);
    if (result is Err<void>) {
      _show(AppLocalizations.of(context).notificationsMarkAllFailed);
    }
  }

  void _show(String text) {
    _messenger.currentState
      ?..removeCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldMessenger(
      key: _messenger,
      child: AheadScaffold(
        title: AppLocalizations.of(context).screenNotifications,
        glow: AheadTone.butter,
        body: StreamBuilder<Snapshot<List<AppNotification>>>(
          stream: _items,
          builder: (context, snapshot) => switch (snapshot.data) {
            null || Loading() => const AheadLoadingState(),
            Failed() => AheadErrorState(onRetry: _retry),
            Empty(:final sync) => _list(context, const [], sync),
            Ready(:final data, :final sync) => _list(context, data, sync),
          },
        ),
      ),
    );
  }

  Widget _list(
    BuildContext context,
    List<AppNotification> items,
    SyncInfo sync,
  ) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.tokens;
    final side = EdgeInsetsDirectional.symmetric(horizontal: tokens.spaceMd);
    final now = _now();
    return ListView(
      padding: EdgeInsetsDirectional.only(bottom: context.scrollEnd),
      children: [
        if (sync.isOffline) AheadOfflineBanner(lastUpdated: sync.lastUpdated),
        Padding(
          padding: side.add(EdgeInsetsDirectional.only(top: tokens.spaceSm)),
          child: const NotificationsPermissionBanner(
            key: ValueKey('notifications.permission-banner'),
          ),
        ),
        if (items.isEmpty)
          AheadEmptyState(
            emoji: '🔔',
            title: l10n.notificationsEmptyTitle,
            message: l10n.notificationsEmptyBody,
          )
        else ...[
          Padding(
            padding: side.add(EdgeInsetsDirectional.only(top: tokens.spaceMd)),
            child: NotificationsHeader(
              unread: items.where((n) => !n.read).length,
              onMarkAllRead: _markingAll
                  ? null
                  : () => unawaited(_markAllRead()),
            ),
          ),
          for (final notification in items)
            Padding(
              padding: side.add(
                EdgeInsetsDirectional.only(top: tokens.spaceSm),
              ),
              child: NotificationTile(
                key: ValueKey('notifications.item.${notification.id}'),
                notification: notification,
                now: now,
                onTap: () => _open(notification),
              ),
            ),
        ],
        Padding(
          padding: side.add(EdgeInsetsDirectional.only(top: tokens.spaceLg)),
          child: DemoModeNotice(body: l10n.notificationsDemoBody),
        ),
      ],
    );
  }
}
