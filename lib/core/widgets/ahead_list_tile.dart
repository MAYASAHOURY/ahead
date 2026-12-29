import 'package:flutter/material.dart';

import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/ahead_date_tile.dart';

/// A row in a list (course, assignment, setting). The leading icon sits in a
/// rounded pastel tile of [tone]. When [onTap] is set, a "forward" chevron is
/// shown; it points left in RTL automatically.
class AheadListTile extends StatelessWidget {
  const AheadListTile({
    required this.title,
    this.subtitle,
    this.leadingIcon,
    this.leading,
    this.onTap,
    this.tone = AheadTone.neutral,
    this.verticalPadding,
    super.key,
  });

  final String title;
  final String? subtitle;
  final IconData? leadingIcon;

  /// Replaces the icon tile (e.g. an [AheadDateTile]).
  final Widget? leading;
  final VoidCallback? onTap;
  final AheadTone tone;

  /// Space above and below the row, inside its tap area. Defaults to the
  /// standard row spacing.
  final double? verticalPadding;

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    final leadingIcon = this.leadingIcon;
    final palette = context.palette;
    return ListTile(
      leading:
          leading ??
          (leadingIcon == null
              ? null
              : AheadIconTile(icon: leadingIcon, tone: tone)),
      // One-line rows are short, so their icon tile needs room of its own.
      contentPadding: EdgeInsetsDirectional.symmetric(
        horizontal: 16,
        vertical: verticalPadding ?? (subtitle == null ? 5 : 0),
      ),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle),
      trailing: onTap == null
          ? null
          : Icon(
              Icons.chevron_right,
              size: 22,
              color: palette.inkSoft.withValues(alpha: 0.7),
            ),
      onTap: onTap,
    );
  }
}

/// A 46 dp continuous-corner square holding an icon, tinted by [tone]
/// (neutral is a cream tile). Decorative: screen readers read the row's text instead.
class AheadIconTile extends StatelessWidget {
  const AheadIconTile({
    required this.icon,
    this.tone = AheadTone.neutral,
    this.size = 46,
    super.key,
  });

  final IconData icon;
  final AheadTone tone;
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final colors = palette.tone(tone);
    final neutral = tone == AheadTone.neutral;
    return ExcludeSemantics(
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: ShapeDecoration(
          shape: aheadShape(size * 0.34),
          color: neutral ? palette.canvas : colors.background,
        ),
        child: Icon(
          icon,
          size: size * 0.47,
          color: neutral ? palette.ink : colors.foreground,
        ),
      ),
    );
  }
}
