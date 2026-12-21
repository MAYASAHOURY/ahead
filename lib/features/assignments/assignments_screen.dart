import 'package:flutter/material.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/domain/domain.dart';

/// S-5 "מטלות" (FR-12, FR-13, US-6 moved deadline; PRD D2).
///
/// All assignments from all courses in the order the contract gives them (by
/// due date). Marking "submitted" is the student's own reminder in ahead;
/// nothing is ever sent to Moodle.
class AssignmentsScreen extends StatefulWidget {
  const AssignmentsScreen({required this.repository, this.clock, super.key});

  final AssignmentsRepository repository;

  /// "Now", for time left and past-due. Defaults to [DateTime.now].
  final DateTime Function()? clock;

  @override
  State<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends State<AssignmentsScreen> {
  late Stream<Snapshot<List<AssignmentItem>>> _stream = widget.repository
      .watchAssignments();

  /// Marks being saved: assignment id → the value shown meanwhile. While an
  /// id is here its checkbox is disabled, so a double tap sends one request.
  final Map<String, bool> _saving = {};

  /// This screen's own SnackBar host: its messages belong to S-5 and don't
  /// follow the student to other tabs or screens (Maya's review on #40).
  final GlobalKey<ScaffoldMessengerState> _messenger = GlobalKey();

  DateTime _now() => (widget.clock ?? DateTime.now)();

  void _retry() =>
      setState(() => _stream = widget.repository.watchAssignments());

  @override
  void didUpdateWidget(AssignmentsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.repository, widget.repository)) {
      _stream = widget.repository.watchAssignments();
    }
  }

  /// Saves [submitted] for [item]. On success offers "ביטול" (unless this
  /// call is itself an undo); on failure the checkbox returns to its stored
  /// value and a message says so.
  Future<void> _setSubmitted(
    AssignmentItem item,
    bool submitted, {
    bool offerUndo = true,
  }) async {
    final id = item.assignment.id;
    if (_saving.containsKey(id)) return;
    setState(() => _saving[id] = submitted);
    final result = await widget.repository.setSubmitted(
      id,
      submitted: submitted,
    );
    if (!mounted) return;
    setState(() => _saving.remove(id));
    final l10n = AppLocalizations.of(context);
    final messenger = _messenger.currentState;
    if (messenger == null) return;
    messenger.hideCurrentSnackBar();
    switch (result) {
      case Ok():
        if (!offerUndo) return;
        final title = item.assignment.title;
        messenger.showSnackBar(
          SnackBar(
            // With an action, a SnackBar stays until dismissed by default;
            // "ביטול" is offered only for the SnackBar's normal duration.
            persist: false,
            content: Text(
              submitted
                  ? l10n.assignmentsMarkedSubmitted(title)
                  : l10n.assignmentsUnmarked(title),
            ),
            action: SnackBarAction(
              label: l10n.assignmentsUndo,
              onPressed: () =>
                  _setSubmitted(item, !submitted, offerUndo: false),
            ),
          ),
        );
      case Err():
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.assignmentsSaveFailed)),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ScaffoldMessenger(
      key: _messenger,
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.screenAssignments)),
        body: SafeArea(
          child: StreamBuilder<Snapshot<List<AssignmentItem>>>(
            stream: _stream,
            builder: (context, snap) =>
                switch (snap.data ?? const Loading<List<AssignmentItem>>()) {
                  Loading() => const AheadLoadingState(),
                  Empty() => AheadEmptyState(
                    icon: Icons.assignment_turned_in_outlined,
                    emoji: '📝',
                    title: l10n.assignmentsEmpty,
                    message: l10n.assignmentsEmptyHelp,
                  ),
                  Failed() => AheadErrorState(onRetry: _retry),
                  Ready(:final data, :final sync) => _list(context, data, sync),
                },
          ),
        ),
      ),
    );
  }

  Widget _list(
    BuildContext context,
    List<AssignmentItem> items,
    SyncInfo sync,
  ) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final now = _now();
    return ListView(
      padding: EdgeInsetsDirectional.only(bottom: tokens.spaceLg),
      children: [
        if (sync.isOffline) AheadOfflineBanner(lastUpdated: sync.lastUpdated),
        Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            tokens.spaceMd,
            tokens.spaceSm,
            tokens.spaceMd,
            tokens.spaceXs,
          ),
          child: Text(
            AppLocalizations.of(context).assignmentsPersonalNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        for (final item in items)
          AssignmentRow(
            key: ValueKey(item.assignment.id),
            item: item,
            now: now,
            shownSubmitted: _saving[item.assignment.id] ?? item.submitted,
            saving: _saving.containsKey(item.assignment.id),
            onChanged: (value) => _setSubmitted(item, value),
          ),
      ],
    );
  }
}

/// One assignment: checkbox "הוגשה", title, course, deadline and time left
/// (or "הוגשה" / "המועד עבר"), and the moved-deadline tag (PRD D2 §6).
class AssignmentRow extends StatelessWidget {
  const AssignmentRow({
    required this.item,
    required this.now,
    required this.shownSubmitted,
    required this.saving,
    required this.onChanged,
    super.key,
  });

  final AssignmentItem item;
  final DateTime now;

  /// The checkbox value: the stored one, or the one being saved.
  final bool shownSubmitted;

  /// True while a save for this row is in flight (checkbox disabled).
  final bool saving;
  final ValueChanged<bool> onChanged;

  bool get overdue => !shownSubmitted && item.assignment.dueAt.isBefore(now);

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final due = item.assignment.dueAt;
    final status = shownSubmitted
        ? l10n.assignmentsSubmitted
        : overdue
        ? l10n.assignmentsOverdue
        : l10n.assignmentsDaysLeft(calendarDaysBetween(now, due));
    final previous = item.previousDueAt;
    final daysLeft = calendarDaysBetween(now, due);
    // Colour = state at a glance: done, late, due within 3 days, later.
    final tone = shownSubmitted
        ? AheadTone.sage
        : overdue
        ? AheadTone.blush
        : daysLeft <= 3
        ? AheadTone.butter
        : AheadTone.neutral;
    final palette = context.palette;
    final radius = BorderRadius.circular(tokens.radiusLg);
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: tokens.spaceMd,
        vertical: tokens.spaceXs + 2,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: tone == AheadTone.neutral ? palette.softShadow : null,
        ),
        child: Material(
          color: palette.tone(tone).background,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: CheckboxListTile(
            value: shownSubmitted,
            onChanged: saving ? null : (value) => onChanged(value ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            contentPadding: EdgeInsetsDirectional.fromSTEB(
              tokens.spaceSm,
              tokens.spaceSm,
              tokens.spaceMd,
              tokens.spaceSm,
            ),
            title: Text(
              item.assignment.title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                fontVariations: const [FontVariation.weight(700)],
              ),
            ),
            secondary: overdue
                ? Icon(Icons.warning_amber_rounded, color: colors.error)
                : null,
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${item.courseName} · ${l10n.assignmentsDueOn(formatDueDate(due))}',
                ),
                Text(
                  status,
                  style: overdue
                      ? theme.textTheme.bodyMedium?.copyWith(
                          color: colors.error,
                          fontWeight: FontWeight.w600,
                        )
                      : null,
                ),
                if (item.deadlineChanged && previous != null)
                  Padding(
                    padding: EdgeInsetsDirectional.only(top: tokens.spaceSm),
                    child: AheadDeadlineChangedTag(from: previous, to: due),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
