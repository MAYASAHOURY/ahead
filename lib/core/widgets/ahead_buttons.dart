import 'package:flutter/material.dart';

/// The main action of a screen (Material 3 filled button). Min size 48×48 dp
/// comes from the theme. Disabled when [onPressed] is null.
class AheadPrimaryButton extends StatelessWidget {
  const AheadPrimaryButton({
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
      return FilledButton(onPressed: onPressed, child: text);
    }
    return FilledButton.icon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: text,
    );
  }
}

/// A secondary action next to a primary one (Material 3 outlined button).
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
