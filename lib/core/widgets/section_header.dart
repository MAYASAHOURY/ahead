import 'package:flutter/material.dart';

import 'package:ahead/core/theme/app_tokens.dart';

/// Heading above a group of content. Marked as a semantic header so screen
/// readers can jump between sections. Optional trailing [actionLabel].
class AheadSectionHeader extends StatelessWidget {
  const AheadSectionHeader({
    required this.title,
    this.actionLabel,
    this.onAction,
    super.key,
  });

  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final actionLabel = this.actionLabel;
    return Padding(
      padding: EdgeInsetsDirectional.symmetric(
        horizontal: tokens.spaceMd,
        vertical: tokens.spaceSm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              header: true,
              child: Text(
                title,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurface,
                ),
              ),
            ),
          ),
          if (actionLabel != null)
            Flexible(
              child: TextButton(onPressed: onAction, child: Text(actionLabel)),
            ),
        ],
      ),
    );
  }
}
