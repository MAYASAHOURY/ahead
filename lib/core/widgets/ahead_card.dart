import 'package:flutter/material.dart';

import 'package:ahead/core/theme/app_tokens.dart';

/// Surface for grouped content (e.g. "next lecture" on My Day).
///
/// [tone] gives the card a pastel meaning (lecture, assignment, done…);
/// neutral cards are white-on-cream with a soft shadow. Tappable when [onTap]
/// is set, with a short press feedback that respects reduced motion; give it
/// a Hebrew [semanticLabel] then, so screen readers announce the whole card
/// as one button. The label replaces the children's semantics, so it must
/// say everything the card shows (including "AI-generated" when relevant).
class AheadCard extends StatefulWidget {
  const AheadCard({
    required this.child,
    this.onTap,
    this.semanticLabel,
    this.tone = AheadTone.neutral,
    this.padding,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final AheadTone tone;

  /// Defaults to 16 dp on every side.
  final EdgeInsetsGeometry? padding;

  @override
  State<AheadCard> createState() => _AheadCardState();
}

class _AheadCardState extends State<AheadCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final palette = context.palette;
    final colors = palette.tone(widget.tone);
    final radius = BorderRadius.circular(tokens.radiusLg);
    final onTap = widget.onTap;
    final reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final content = ConstrainedBox(
      constraints: BoxConstraints(minHeight: tokens.minTapTarget),
      child: Padding(
        padding: widget.padding ?? EdgeInsetsDirectional.all(tokens.spaceMd),
        child: widget.child,
      ),
    );
    Widget card = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: widget.tone == AheadTone.neutral ? palette.softShadow : null,
      ),
      child: Material(
        color: colors.background,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: onTap == null
            ? content
            : InkWell(
                onTap: onTap,
                onHighlightChanged: _setPressed,
                child: content,
              ),
      ),
    );
    if (onTap != null && !reduceMotion) {
      card = AnimatedScale(
        scale: _pressed ? 0.98 : 1,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: card,
      );
    }
    final label = widget.semanticLabel;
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
