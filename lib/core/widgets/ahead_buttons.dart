import 'package:flutter/material.dart';

/// The main action of a screen: a charcoal pill (filled button). Min size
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
        ? FilledButton.styleFrom(
            backgroundColor: colors.error,
            foregroundColor: colors.onError,
          )
        : null;
    if (icon == null) {
      return FilledButton(onPressed: onPressed, style: style, child: text);
    }
    return FilledButton.icon(
      onPressed: onPressed,
      style: style,
      icon: Icon(icon),
      label: text,
    );
  }
}

/// A secondary action next to a primary one: an outlined pill.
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
    if (icon == null) {
      return OutlinedButton(onPressed: onPressed, child: text);
    }
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: text,
    );
  }
}
