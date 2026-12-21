import 'package:flutter/material.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/ahead_emoji.dart';
import 'package:ahead/core/widgets/ahead_format.dart';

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
            SizedBox.square(
              dimension: 28,
              child: CircularProgressIndicator(
                semanticsLabel: text,
                strokeWidth: 3,
              ),
            ),
            SizedBox(height: tokens.spaceMd),
            ExcludeSemantics(
              child: Text(
                text,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: context.palette.inkSoft,
                ),
              ),
            ),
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
    this.emoji,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  /// Shown instead of [icon] when set (decorative, not read aloud).
  final String? emoji;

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
      emoji: emoji,
      tone: AheadTone.powder,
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
      tone: AheadTone.blush,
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
    // Always HH:MM, 24-hour (PRD: "עודכן לאחרונה 07:15").
    final time = formatTime24(lastUpdated);
    return Semantics(
      liveRegion: true,
      child: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          tokens.spaceMd,
          tokens.spaceSm,
          tokens.spaceMd,
          0,
        ),
        child: Material(
          color: theme.colorScheme.secondaryContainer,
          borderRadius: BorderRadius.circular(tokens.radiusMd),
          child: Padding(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: tokens.spaceMd,
              vertical: tokens.spaceSm + 2,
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
                    ).offlineLastUpdated(ltrIsolate(time)),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StateLayout extends StatelessWidget {
  const _StateLayout({
    required this.icon,
    required this.tone,
    required this.title,
    this.emoji,
    this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final AheadTone tone;
  final String title;
  final String? emoji;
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
              child: Container(
                width: tokens.iconSizeLg + 40,
                height: tokens.iconSizeLg + 40,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: context.palette.tone(tone).background,
                  shape: BoxShape.circle,
                ),
                child: switch (emoji) {
                  final emoji? => AheadEmoji(
                    emoji,
                    size: tokens.iconSizeLg - 6,
                  ),
                  null => Icon(
                    icon,
                    size: tokens.iconSizeLg - 8,
                    color: context.palette.tone(tone).foreground,
                  ),
                },
              ),
            ),
            SizedBox(height: tokens.spaceLg),
            Semantics(
              header: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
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
              FilledButton(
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
