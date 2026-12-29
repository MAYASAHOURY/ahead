import 'package:flutter/material.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/widgets/widgets.dart';

/// A screen that is not part of the Sprint 01 demo: calendar (S-3),
/// notifications (S-6), lecture mode (S-8) and practice (S-9). It has its
/// real route and title, and says plainly that it is planned for the next
/// sprint, so the student never meets a dead end or a broken page.
class PlannedScreen extends StatelessWidget {
  const PlannedScreen({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AheadScaffold(
      title: title,
      // As a tab it gets a tab's large title; opened from a screen, not.
      large: !(ModalRoute.of(context)?.canPop ?? false),
      glow: AheadTone.sage,
      body: AheadEmptyState(
        emoji: '🌿',
        title: l10n.plannedTitle,
        message: l10n.plannedMessage,
      ),
    );
  }
}
