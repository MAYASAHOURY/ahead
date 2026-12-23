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
    final style = theme.textTheme.labelMedium?.copyWith(
      fontSize: 12.5,
      letterSpacing: 0,
      color: foreground,
    );
    final icon = this.icon;
    return DecoratedBox(
      // A capsule on one line, a neat rounded box when the text wraps.
      decoration: ShapeDecoration(shape: aheadShape(14), color: background),
      child: Padding(
        padding: EdgeInsetsDirectional.symmetric(
          horizontal: tokens.spaceSm + 3,
          vertical: tokens.spaceXs + 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: (style?.fontSize ?? 12) + 3, color: foreground),
              SizedBox(width: tokens.spaceXs + 1),
            ],
            Flexible(child: _BalancedText(label, style: style)),
          ],
        ),
      ),
    );
  }
}

/// Text that, when it needs more than one line, breaks into lines of similar
/// length, so a date is never left alone on the last one.
class _BalancedText extends StatefulWidget {
  const _BalancedText(this.text, {this.style});

  final String text;
  final TextStyle? style;

  @override
  State<_BalancedText> createState() => _BalancedTextState();
}

class _BalancedTextState extends State<_BalancedText> {
  @override
  void initState() {
    super.initState();
    // A fallback font (the arrow, on the web) can arrive after the first
    // layout and change the text's width: measure again then.
    PaintingBinding.instance.systemFonts.addListener(_measureAgain);
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_measureAgain);
    super.dispose();
  }

  void _measureAgain() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) => ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: _balancedWidth(context, constraints.maxWidth),
        ),
        child: Text(widget.text, style: widget.style),
      ),
    );
  }

  /// The narrowest width that keeps the same number of lines as [maxWidth].
  double _balancedWidth(BuildContext context, double maxWidth) {
    if (!maxWidth.isFinite) return maxWidth;
    final painter = TextPainter(
      text: TextSpan(
        text: widget.text,
        style: DefaultTextStyle.of(context).style
            .merge(widget.style)
            .merge(
              // Text draws bold when the system's Bold Text is on.
              MediaQuery.boldTextOf(context)
                  ? const TextStyle(fontWeight: FontWeight.bold)
                  : null,
            ),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
    )..layout(maxWidth: maxWidth);
    final lines = painter.computeLineMetrics().length;
    var width = maxWidth;
    if (lines > 1) {
      var low = maxWidth / 2;
      while (width - low > 1) {
        final middle = (low + width) / 2;
        painter.layout(maxWidth: middle);
        if (painter.computeLineMetrics().length > lines) {
          low = middle;
        } else {
          width = middle;
        }
      }
    }
    painter.dispose();
    return width.ceilToDouble().clamp(0, maxWidth);
  }
}
