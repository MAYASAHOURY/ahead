import 'package:flutter/material.dart';

import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/core/l10n/generated/app_localizations.dart';

/// Always-visible notice that a Sprint 01 feature runs in demo mode (PRD M1
/// §8, M2 §7). [body] says what is not real on that screen; defaults to the
/// sign-in text.
class DemoModeNotice extends StatelessWidget {
  const DemoModeNotice({this.body, super.key});

  final String? body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final colors = theme.colorScheme;
    final l10n = AppLocalizations.of(context);
    final body = this.body ?? l10n.authDemoModeBody;
    return Semantics(
      container: true,
      label: '${l10n.authDemoModeTitle}. $body',
      excludeSemantics: true,
      child: AheadSurface(
        tone: AheadTone.lilac,
        radius: 24,
        child: Padding(
          padding: EdgeInsetsDirectional.all(tokens.spaceMd),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                AheadIcons.info,
                size: 22,
                color: colors.onTertiaryContainer,
              ),
              SizedBox(width: tokens.spaceSm + 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.authDemoModeTitle,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: colors.onTertiaryContainer,
                      ),
                    ),
                    Text(
                      body,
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
