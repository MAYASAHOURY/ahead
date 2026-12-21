import 'package:flutter/material.dart';

/// Tactile press feedback: the child sinks slightly under the finger and
/// springs back. Purely visual: it listens to pointers without taking part
/// in gestures, so taps, focus and semantics of the child are untouched.
/// Does nothing when disabled or when the system asks for reduced motion.
class AheadPressable extends StatefulWidget {
  const AheadPressable({
    required this.child,
    this.enabled = true,
    this.scale = 0.97,
    super.key,
  });

  final Widget child;
  final bool enabled;
  final double scale;

  @override
  State<AheadPressable> createState() => _AheadPressableState();
}

class _AheadPressableState extends State<AheadPressable> {
  bool _down = false;

  void _set(bool value) {
    if (mounted && _down != value) setState(() => _down = value);
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final pressed = _down && widget.enabled && !still;
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: pressed ? widget.scale : 1,
        duration: Duration(milliseconds: pressed ? 90 : 320),
        curve: pressed ? Curves.easeOut : Curves.easeOutBack,
        child: widget.child,
      ),
    );
  }
}
