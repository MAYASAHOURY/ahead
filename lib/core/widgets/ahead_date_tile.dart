import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:ahead/core/theme/app_tokens.dart';

/// A small tear-off calendar page (month over day) for a deadline or a
/// lecture. Decorative: the row's text says the full date, so screen readers
/// skip this and it keeps its size at large text settings.
class AheadDateTile extends StatelessWidget {
  const AheadDateTile({
    required this.date,
    this.tone = AheadTone.neutral,
    super.key,
  });

  final DateTime date;
  final AheadTone tone;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final colors = palette.tone(tone);
    final neutral = tone == AheadTone.neutral;
    final locale = Localizations.localeOf(context).toString();
    final text = Theme.of(context).textTheme;
    return ExcludeSemantics(
      child: MediaQuery.withNoTextScaling(
        child: Container(
          width: 46,
          height: 50,
          decoration: ShapeDecoration(
            shape: aheadShape(15),
            color: neutral ? palette.canvas : colors.background,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                DateFormat.MMM(locale).format(date),
                maxLines: 1,
                style: text.labelSmall?.copyWith(
                  fontSize: 11,
                  height: 1.1,
                  color: neutral ? palette.inkSoft : colors.foreground,
                ),
              ),
              Text(
                '${date.day}',
                style: text.titleLarge?.copyWith(
                  fontSize: 21,
                  height: 1.1,
                  letterSpacing: -0.5,
                  color: palette.ink,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
