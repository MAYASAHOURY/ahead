import 'package:flutter/material.dart';

import 'package:ahead/core/theme/app_tokens.dart';

/// An inset, rounded group of rows (iOS "inset grouped" list): white on the
/// cream canvas, hairline separators between rows. Rows keep their own
/// semantics and tap behaviour; this only frames them.
class AheadGroup extends StatelessWidget {
  const AheadGroup({required this.children, this.margin, super.key});

  final List<Widget> children;

  /// Defaults to 16 dp left and right, 4 dp top and bottom.
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final palette = context.palette;
    if (children.isEmpty) return const SizedBox.shrink();
    final radius = BorderRadius.circular(tokens.radiusLg);
    return Padding(
      padding:
          margin ??
          EdgeInsetsDirectional.symmetric(
            horizontal: tokens.spaceMd,
            vertical: tokens.spaceXs,
          ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: palette.softShadow,
        ),
        child: Material(
          color: palette.paper,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0)
                  Divider(indent: tokens.spaceMd + 54, endIndent: 0, height: 1),
                children[i],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
