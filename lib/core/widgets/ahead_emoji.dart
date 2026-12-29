import 'package:flutter/material.dart';

/// A decorative emoji, rendered by the platform's own emoji font (Apple's on
/// iOS, the system's on Android, Noto on the web). Never read by screen
/// readers: the text beside it carries the meaning. Scales with the text it
/// sits next to when [style] is that text's style.
class AheadEmoji extends StatelessWidget {
  const AheadEmoji(this.emoji, {this.style, this.size, super.key});

  final String emoji;
  final TextStyle? style;

  /// Overrides the size taken from [style].
  final double? size;

  @override
  Widget build(BuildContext context) {
    final base = style ?? DefaultTextStyle.of(context).style;
    return ExcludeSemantics(
      child: Text(
        emoji,
        textDirection: TextDirection.ltr,
        style: base.copyWith(
          fontSize: size ?? base.fontSize,
          // Colour fonts ignore the text colour; height 1 keeps rows aligned.
          height: 1.1,
          fontWeight: FontWeight.w400,
          fontVariations: const [],
        ),
      ),
    );
  }
}
