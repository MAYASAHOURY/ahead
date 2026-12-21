import 'package:flutter/material.dart';

import 'package:ahead/core/theme/app_tokens.dart';

/// A small capsule label ("AI-generated", "deadline moved", "due in 3 days")
/// in one of the pastel [tone]s. Wraps to more lines at large text sizes.
class AheadPill extends StatelessWidget {
  const AheadPill({
    required this.label,
    this.icon,
    this.tone = AheadTone.neutral,
    this.emphasized = false,
    super.key,
  });

  final String label;
  final IconData? icon;
  final AheadTone tone;

  /// Inverted (dark capsule, pastel text) for the one thing to notice first.
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final palette = context.palette;
    final colors = palette.tone(tone);
    final neutral = tone == AheadTone.neutral;
    final background = emphasized
        ? palette.ink
        : neutral
        ? palette.canvas
        : colors.background;
    final foreground = emphasized
        ? (neutral ? Colors.white : colors.background)
        : colors.foreground;
    final style = theme.textTheme.labelMedium?.copyWith(color: foreground);
    final icon = this.icon;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: tokens.spaceSm + 2,
          vertical: tokens.spaceXs + 1,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: (style?.fontSize ?? 12) + 3, color: foreground),
              SizedBox(width: tokens.spaceXs),
            ],
            Flexible(child: Text(label, style: style)),
          ],
        ),
      ),
    );
  }
}
