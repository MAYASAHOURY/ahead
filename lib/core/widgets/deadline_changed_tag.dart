import 'package:flutter/material.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/ahead_format.dart';

/// "מועד ההגשה השתנה: 12.12 ← 15.12" (US-6 edge), shown on an assignment
/// whose deadline moved. Used by My Day (D1) and Assignments (D2).
class AheadDeadlineChangedTag extends StatelessWidget {
  const AheadDeadlineChangedTag({
    required this.from,
    required this.to,
    super.key,
  });

  /// The earlier deadline.
  final DateTime from;

  /// The current deadline.
  final DateTime to;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final colors = theme.colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.tertiaryContainer,
        borderRadius: BorderRadius.circular(tokens.radiusSm),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: tokens.spaceSm,
          vertical: tokens.spaceXs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.event_repeat,
              size: 18,
              color: colors.onTertiaryContainer,
            ),
            SizedBox(width: tokens.spaceXs),
            Flexible(
              child: Text(
                AppLocalizations.of(context).deadlineChangedTag(
                  ltrIsolate(formatShortDate(from)),
                  ltrIsolate(formatShortDate(to)),
                ),
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.onTertiaryContainer,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
