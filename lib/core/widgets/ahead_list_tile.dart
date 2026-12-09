import 'package:flutter/material.dart';

/// A row in a list (course, assignment, setting). When [onTap] is set, a
/// "forward" chevron is shown; it points left in RTL automatically.
class AheadListTile extends StatelessWidget {
  const AheadListTile({
    required this.title,
    this.subtitle,
    this.leadingIcon,
    this.onTap,
    super.key,
  });

  final String title;
  final String? subtitle;
  final IconData? leadingIcon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final subtitle = this.subtitle;
    return ListTile(
      leading: leadingIcon == null ? null : Icon(leadingIcon),
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle),
      trailing: onTap == null ? null : const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
