import 'package:flutter/material.dart';

import 'package:ahead/core/theme/app_tokens.dart';

/// A row in a list (course, assignment, setting). The leading icon sits in a
/// rounded pastel tile of [tone]. When [onTap] is set, a "forward" chevron is
/// shown; it points left in RTL automatically.
class AheadListTile extends StatelessWidget {
  const AheadListTile({
    required this.title,
    this.subtitle,
    this.leadingIcon,
    this.onTap,
    this.tone = AheadTone.neutral,
    super.key,
  });

  final String title;
  final String? subtitle;
  final IconData? leadingIcon;
  final VoidCallback? onTap;
  final AheadTone tone;

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    final leadingIcon = this.leadingIcon;
    final palette = context.palette;
    return ListTile(
      leading: leadingIcon == null
          ? null
          : AheadIconTile(icon: leadingIcon, tone: tone),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle),
      trailing: onTap == null
          ? null
          : Icon(Icons.chevron_right, color: palette.inkSoft),
      onTap: onTap,
    );
  }
}

/// A 40 dp rounded square holding an icon, tinted by [tone] (neutral is a
/// cream tile). Decorative: screen readers read the row's text instead.
class AheadIconTile extends StatelessWidget {
  const AheadIconTile({
    required this.icon,
    this.tone = AheadTone.neutral,
    this.size = 40,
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
        decoration: BoxDecoration(
          color: neutral ? palette.canvas : colors.background,
          borderRadius: BorderRadius.circular(size * 0.32),
        ),
        child: Icon(
          icon,
          size: size * 0.52,
          color: neutral ? palette.ink : colors.foreground,
        ),
      ),
    );
  }
}
