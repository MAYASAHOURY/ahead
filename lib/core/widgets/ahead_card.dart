import 'package:flutter/material.dart';

import 'package:ahead/core/theme/app_tokens.dart';

/// Surface for grouped content (e.g. "next lecture" on My Day).
///
/// Tappable when [onTap] is set; give it a Hebrew [semanticLabel] then, so
/// screen readers announce the whole card as one button. The label replaces
/// the children's semantics, so it must say everything the card shows
/// (including "AI-generated" when relevant).
class AheadCard extends StatelessWidget {
  const AheadCard({
    required this.child,
    this.onTap,
    this.semanticLabel,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: tokens.minTapTarget),
      child: Padding(
        padding: EdgeInsetsDirectional.all(tokens.spaceMd),
        child: child,
      ),
    );
    final card = Card(
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
    if (semanticLabel == null) {
      return card;
    }
    return Semantics(
      container: true,
      button: onTap != null,
      label: semanticLabel,
      excludeSemantics: true,
      child: card,
    );
  }
}
