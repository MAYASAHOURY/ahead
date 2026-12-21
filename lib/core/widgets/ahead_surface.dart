import 'package:flutter/material.dart';

import 'package:ahead/core/theme/app_tokens.dart';

/// The one raised surface of the app: continuous (superellipse) corners, a
/// soft top-to-bottom light, a bright edge and a layered shadow tinted by
/// [tone]. Cards, groups and tiles are all built on it.
class AheadSurface extends StatelessWidget {
  const AheadSurface({
    required this.child,
    this.tone = AheadTone.neutral,
    this.radius,
    this.gradient,
    super.key,
  });

  final Widget child;
  final AheadTone tone;

  /// Defaults to the card radius.
  final double? radius;

  /// Overrides the tone's own light (hero cards).
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final radius = this.radius ?? context.tokens.radiusLg;
    return DecoratedBox(
      decoration: ShapeDecoration(
        shape: aheadShape(radius),
        color: palette.tone(tone).background,
        shadows: palette.shadow(tone),
      ),
      // The light is a clipped box, not the shape's own gradient: browsers
      // paint a gradient inside a superellipse as one flat colour.
      child: Material(
        type: MaterialType.transparency,
        shape: aheadShape(radius),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            gradient: gradient ?? palette.surface(tone),
          ),
          child: child,
        ),
      ),
    );
  }
}
