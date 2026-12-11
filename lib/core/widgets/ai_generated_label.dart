import 'package:flutter/material.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_tokens.dart';

/// Badge required on every piece of AI-generated content (summaries,
/// explanations, practice questions). Screen readers hear a full sentence.
class AiGeneratedLabel extends StatelessWidget {
  const AiGeneratedLabel({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final foreground = theme.colorScheme.onTertiaryContainer;
    return Semantics(
      label: l10n.aiGeneratedSemantics,
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colorScheme.tertiaryContainer,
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
                Icons.auto_awesome_outlined,
                size: theme.textTheme.labelMedium?.fontSize,
                color: foreground,
              ),
              SizedBox(width: tokens.spaceXs),
              Flexible(
                child: Text(
                  l10n.aiGeneratedLabel,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: foreground,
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
