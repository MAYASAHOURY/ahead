import 'dart:async';

import 'package:flutter/material.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/ahead_emoji.dart';
import 'package:ahead/core/widgets/ahead_format.dart';
import 'package:ahead/core/widgets/ahead_buttons.dart';
import 'package:ahead/core/widgets/ahead_icons.dart';
import 'package:ahead/core/widgets/ahead_surface.dart';

/// Shown while async content loads: the outline of the page to come (a hero
/// and two rows), breathing softly. Screen readers hear the loading text.
class AheadLoadingState extends StatefulWidget {
  const AheadLoadingState({this.label, super.key});

  /// Defaults to the localized "loading" text.
  final String? label;

  @override
  State<AheadLoadingState> createState() => _AheadLoadingStateState();
}

class _AheadLoadingStateState extends State<AheadLoadingState>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breath = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeDisableAnimationsOf(context) ?? false) {
      _breath.value = 0;
    } else if (!_breath.isAnimating) {
      unawaited(_breath.repeat(reverse: true));
    }
  }

  @override
  void dispose() {
    _breath.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final palette = context.palette;
    final text = widget.label ?? AppLocalizations.of(context).loadingLabel;
    Widget bar(double width, double height) => Align(
      alignment: AlignmentDirectional.centerStart,
      child: Container(
        width: width,
        height: height,
        decoration: ShapeDecoration(
          shape: const StadiumBorder(),
          color: palette.hairline,
        ),
      ),
    );
    Widget block(double height, List<Widget> lines) => Container(
      constraints: BoxConstraints(minHeight: height),
      padding: const EdgeInsetsDirectional.all(20),
      decoration: ShapeDecoration(
        shape: aheadShape(tokens.radiusLg),
        color: palette.paper,
        shadows: palette.shadow(AheadTone.neutral),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: lines,
      ),
    );
    return Semantics(
      container: true,
      label: text,
      child: ExcludeSemantics(
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
          padding: EdgeInsetsDirectional.all(tokens.spaceMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              FadeTransition(
                opacity: _breath.drive(Tween(begin: 1, end: 0.55)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    block(168, [
                      bar(72, 12),
                      SizedBox(height: tokens.spaceMd),
                      bar(148, 34),
                      SizedBox(height: tokens.spaceLg),
                      bar(200, 14),
                    ]),
                    SizedBox(height: tokens.spaceLg),
                    block(76, [
                      bar(170, 14),
                      const SizedBox(height: 10),
                      bar(110, 10),
                    ]),
                    SizedBox(height: tokens.spaceSm + 4),
                    block(76, [
                      bar(150, 14),
                      const SizedBox(height: 10),
                      bar(130, 10),
                    ]),
                  ],
                ),
              ),

              SizedBox(height: tokens.spaceMd),
              Text(
                text,
                textAlign: TextAlign.center,
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(color: palette.inkSoft),
              ),
            ],
          ),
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
    this.icon = AheadIcons.empty,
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
      icon: AheadIcons.error,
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
        child: AheadSurface(
          tone: AheadTone.powder,
          radius: tokens.radiusMd,
          child: Padding(
            padding: EdgeInsetsDirectional.symmetric(
              horizontal: tokens.spaceMd,
              vertical: tokens.spaceSm + 4,
            ),
            child: Row(
              children: [
                Icon(
                  AheadIcons.offline,
                  size: 20,
                  color: theme.colorScheme.onSecondaryContainer,
                ),
                SizedBox(width: tokens.spaceSm + 2),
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
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: AheadSurface(
            tone: tone,
            radius: tokens.radiusXl,
            child: SizedBox.square(
              dimension: tokens.iconSizeLg + 52,
              child: Center(
                child: switch (emoji) {
                  final emoji? => AheadEmoji(emoji, size: 46),
                  null => Icon(
                    icon,
                    size: 40,
                    color: context.palette.tone(tone).foreground,
                  ),
                },
              ),
            ),
          ),
        ),
        SizedBox(height: tokens.spaceLg + 4),
        Semantics(
          header: true,
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(fontSize: 23),
          ),
        ),
        if (message != null) ...[
          SizedBox(height: tokens.spaceSm),
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        if (actionLabel != null && onAction != null) ...[
          SizedBox(height: tokens.spaceLg),
          AheadPrimaryButton(label: actionLabel, onPressed: onAction),
        ],
      ],
    );
    EdgeInsetsGeometry padding(double bottom) => EdgeInsetsDirectional.fromSTEB(
      tokens.spaceLg,
      tokens.spaceLg,
      tokens.spaceLg,
      tokens.spaceLg + bottom,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        // Shown inside a list, which already keeps clear of the tab bar.
        if (!constraints.hasBoundedHeight) {
          return Center(
            child: Padding(padding: padding(0), child: content),
          );
        }
        // Shown as a whole screen: centred, scrollable when it doesn't fit
        // (large text, small phones), and clear of the floating tab bar.
        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(padding: padding(bottomInset), child: content),
            ),
          ),
        );
      },
    );
  }
}
