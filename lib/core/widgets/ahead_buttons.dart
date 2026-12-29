import 'package:flutter/material.dart';

import 'package:ahead/core/widgets/ahead_pressable.dart';

/// The main action of a screen: a lit charcoal pill that sinks when pressed. Min size
/// 48×48 dp comes from the theme. Disabled when [onPressed] is null.
/// [destructive] paints it in the error colour (e.g. "delete all data").
class AheadPrimaryButton extends StatelessWidget {
  const AheadPrimaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    this.destructive = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final text = Text(label, textAlign: TextAlign.center);
    final colors = Theme.of(context).colorScheme;
    final style = destructive
        ? ButtonStyle(
            backgroundColor: WidgetStateProperty.resolveWith(
              (s) => s.contains(WidgetState.disabled) ? null : colors.error,
            ),
            shadowColor: WidgetStatePropertyAll(
              colors.error.withValues(alpha: 0.5),
            ),
          )
        : null;
    return AheadPressable(
      enabled: onPressed != null,
      child: icon == null
          ? FilledButton(onPressed: onPressed, style: style, child: text)
          : FilledButton.icon(
              onPressed: onPressed,
              style: style,
              icon: Icon(icon),
              label: text,
            ),
    );
  }
}

/// A secondary action next to a primary one: a raised white pill.
class AheadSecondaryButton extends StatelessWidget {
  const AheadSecondaryButton({
    required this.label,
    required this.onPressed,
    this.icon,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final text = Text(label, textAlign: TextAlign.center);
    return AheadPressable(
      enabled: onPressed != null,
      child: icon == null
          ? OutlinedButton(onPressed: onPressed, child: text)
          : OutlinedButton.icon(
              onPressed: onPressed,
              icon: Icon(icon),
              label: text,
            ),
    );
  }
}
