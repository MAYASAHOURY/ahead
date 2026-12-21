import 'package:flutter/material.dart';

import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/ahead_surface.dart';

/// An inset, rounded group of rows (iOS "inset grouped" list) with hairline
/// separators that start under the text. Rows keep their own semantics and
/// tap behaviour; this only frames them.
class AheadGroup extends StatelessWidget {
  const AheadGroup({
    required this.children,
    this.margin,
    this.dividerIndent = 76,
    super.key,
  });

  final List<Widget> children;

  /// Defaults to 16 dp left and right.
  final EdgeInsetsGeometry? margin;

  /// Where separators start: the row's text edge.
  final double dividerIndent;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    if (children.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding:
          margin ?? EdgeInsetsDirectional.symmetric(horizontal: tokens.spaceMd),
      child: AheadSurface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < children.length; i++) ...[
              if (i > 0)
                Divider(indent: dividerIndent, endIndent: 16, height: 1),
              children[i],
            ],
          ],
        ),
      ),
    );
  }
}
