import 'package:flutter/material.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_tokens.dart';

/// Unicode isolates so a left-to-right snippet (time, code) keeps its order
/// inside a Hebrew sentence (LRI … PDI).
String _ltrIsolate(String text) => '\u2066$text\u2069';

/// Shown while async content loads.
class AheadLoadingState extends StatelessWidget {
  const AheadLoadingState({this.label, super.key});

  /// Defaults to the localized "loading" text.
  final String? label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final text = label ?? AppLocalizations.of(context).loadingLabel;
    return Center(
      child: Padding(
        padding: EdgeInsetsDirectional.all(tokens.spaceLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(semanticsLabel: text),
            SizedBox(height: tokens.spaceMd),
            ExcludeSemantics(child: Text(text, textAlign: TextAlign.center)),
          ],
        ),
      ),
    );
  }
}

/// Shown when there is nothing to display. Optional single [action].
class AheadEmptyState extends StatelessWidget {
  const AheadEmptyState({
    this.title,
    this.message,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  /// Defaults to the localized "nothing here yet" text.
  final String? title;
  final String? message;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return _StateLayout(
      icon: icon,
      iconColor: Theme.of(context).colorScheme.onSurfaceVariant,
      title: title ?? AppLocalizations.of(context).emptyTitle,
      message: message,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }
}

/// Shown when loading failed. [onRetry] adds a localized "try again" button.
class AheadErrorState extends StatelessWidget {
  const AheadErrorState({this.title, this.message, this.onRetry, super.key});

  final String? title;
  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _StateLayout(
      icon: Icons.error_outline,
      iconColor: Theme.of(context).colorScheme.error,
      title: title ?? l10n.errorTitle,
      message: message ?? l10n.errorMessage,
      actionLabel: onRetry == null ? null : l10n.retryAction,
      onAction: onRetry,
    );
  }
}

/// Offline bar for screens showing cached data (NFR-13):
/// "no connection · last updated HH:MM".
class AheadOfflineBanner extends StatelessWidget {
  const AheadOfflineBanner({required this.lastUpdated, super.key});

  final DateTime lastUpdated;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    // Always HH:MM, 24-hour (PRD: "עודכן לאחרונה 07:15"); the Hebrew
    // Material format would drop the leading zero (7:15).
    final time =
        '${lastUpdated.hour.toString().padLeft(2, '0')}:'
        '${lastUpdated.minute.toString().padLeft(2, '0')}';
    return Semantics(
      liveRegion: true,
      child: Material(
        color: theme.colorScheme.secondaryContainer,
        child: Padding(
          padding: EdgeInsetsDirectional.symmetric(
            horizontal: tokens.spaceMd,
            vertical: tokens.spaceSm,
          ),
          child: Row(
            children: [
              Icon(
                Icons.cloud_off_outlined,
                color: theme.colorScheme.onSecondaryContainer,
              ),
              SizedBox(width: tokens.spaceSm),
              Expanded(
                child: Text(
                  AppLocalizations.of(
                    context,
                  ).offlineLastUpdated(_ltrIsolate(time)),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StateLayout extends StatelessWidget {
  const _StateLayout({
    required this.icon,
    required this.iconColor,
    required this.title,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String? message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final message = this.message;
    final actionLabel = this.actionLabel;
    return Center(
      child: Padding(
        padding: EdgeInsetsDirectional.all(tokens.spaceLg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExcludeSemantics(
              child: Icon(icon, size: tokens.iconSizeLg, color: iconColor),
            ),
            SizedBox(height: tokens.spaceMd),
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ),
            if (message != null) ...[
              SizedBox(height: tokens.spaceSm),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              SizedBox(height: tokens.spaceLg),
              FilledButton.tonal(
                onPressed: onAction,
                child: Text(actionLabel, textAlign: TextAlign.center),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
