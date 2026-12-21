import 'package:flutter/material.dart';

import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/ahead_pressable.dart';
import 'package:ahead/core/widgets/ahead_surface.dart';

/// Surface for grouped content (e.g. "next lecture" on My Day).
///
/// [tone] gives the card a pastel meaning (lecture, assignment, done…).
/// Tappable when [onTap] is set, with a short press feedback that respects
/// reduced motion; give it a Hebrew [semanticLabel] then, so screen readers
/// announce the whole card as one button. The label replaces the children's
/// semantics, so it must say everything the card shows (including
/// "AI-generated" when relevant).
class AheadCard extends StatelessWidget {
  const AheadCard({
    required this.child,
    this.onTap,
    this.semanticLabel,
    this.tone = AheadTone.neutral,
    this.padding,
    this.radius,
    this.gradient,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final AheadTone tone;

  /// Defaults to 20 dp on every side.
  final EdgeInsetsGeometry? padding;

  /// Defaults to the card radius.
  final double? radius;

  /// Replaces the tone's own background light (hero cards).
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final onTap = this.onTap;
    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: tokens.minTapTarget),
      child: Padding(
        padding: padding ?? const EdgeInsetsDirectional.all(20),
        child: child,
      ),
    );
    Widget card = AheadSurface(
      tone: tone,
      radius: radius,
      gradient: gradient,
      child: onTap == null ? content : InkWell(onTap: onTap, child: content),
    );
    if (onTap != null) {
      card = AheadPressable(scale: 0.98, child: card);
    }
    final label = semanticLabel;
    if (label == null) {
      return card;
    }
    return Semantics(
      container: true,
      button: onTap != null,
      label: label,
      excludeSemantics: true,
      child: card,
    );
  }
}
