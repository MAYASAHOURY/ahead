import 'package:flutter/material.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/widgets/widgets.dart';

/// Temporary screen for a route whose real UI arrives in a later week.
/// Shows the screen title, an "under construction" state and optional
/// navigation entries ([children]).
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    required this.title,
    this.actions = const [],
    this.children = const [],
    super.key,
  });

  final String title;
  final List<Widget> actions;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(title), actions: actions),
      body: ListView(
        children: [
          AheadEmptyState(
            icon: Icons.construction_outlined,
            title: l10n.placeholderTitle,
            message: l10n.placeholderMessage,
          ),
          ...children,
        ],
      ),
    );
  }
}
