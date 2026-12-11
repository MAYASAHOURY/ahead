import 'package:flutter/material.dart';

import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/features/auth/auth_strings.dart';

/// Always-visible notice that Sprint 01 authentication is a demo, not real
/// secure sign-in (PRD M1 §8).
class DemoModeNotice extends StatelessWidget {
  const DemoModeNotice({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final colors = theme.colorScheme;
    return Semantics(
      container: true,
      label: '${AuthStrings.demoModeTitle}. ${AuthStrings.demoModeBody}',
      excludeSemantics: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.tertiaryContainer,
          borderRadius: BorderRadius.circular(tokens.radiusMd),
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.all(tokens.spaceMd),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: colors.onTertiaryContainer),
              SizedBox(width: tokens.spaceSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AuthStrings.demoModeTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: colors.onTertiaryContainer,
                      ),
                    ),
                    Text(
                      AuthStrings.demoModeBody,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onTertiaryContainer,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
