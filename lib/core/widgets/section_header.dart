import 'package:flutter/material.dart';

import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/ahead_emoji.dart';

/// Heading above a group of content. Marked as a semantic header so screen
/// readers can jump between sections. Optional trailing [actionLabel].
class AheadSectionHeader extends StatelessWidget {
  const AheadSectionHeader({
    required this.title,
    this.actionLabel,
    this.onAction,
    this.emoji,
    super.key,
  });

  final String title;

  /// Optional decorative emoji before the title (not read aloud).
  final String? emoji;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final actionLabel = this.actionLabel;
    final emoji = this.emoji;
    final style = theme.textTheme.titleLarge?.copyWith(
      fontSize: 21,
      color: theme.colorScheme.onSurface,
    );
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        tokens.spaceLg,
        tokens.spaceLg - 4,
        tokens.spaceSm + 4,
        tokens.spaceSm,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (emoji != null) ...[
            AheadEmoji(emoji, style: style),
            SizedBox(width: tokens.spaceSm),
          ],
          Expanded(
            child: Semantics(header: true, child: Text(title, style: style)),
          ),
          if (actionLabel != null)
            Flexible(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: TextButton(
                  onPressed: onAction,
                  child: Text(actionLabel),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A heading together with its content: one block of a page.
class AheadSection extends StatelessWidget {
  const AheadSection({required this.title, required this.children, super.key});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AheadSectionHeader(title: title),
      ...children,
    ],
  );
}
