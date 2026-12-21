import 'package:flutter/material.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/ahead_icons.dart';
import 'package:ahead/core/widgets/ahead_pill.dart';

/// Badge required on every piece of AI-generated content (summaries,
/// explanations, practice questions). Screen readers hear a full sentence.
class AiGeneratedLabel extends StatelessWidget {
  const AiGeneratedLabel({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Semantics(
      label: l10n.aiGeneratedSemantics,
      excludeSemantics: true,
      child: AheadPill(
        label: l10n.aiGeneratedLabel,
        icon: AheadIcons.summaryReady,
        tone: AheadTone.lilac,
      ),
    );
  }
}
