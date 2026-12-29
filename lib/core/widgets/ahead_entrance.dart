import 'dart:async';

import 'package:flutter/material.dart';

/// Sections glide up into place one after another when a screen's content
/// first appears. A row that scrolls back into view later does not move
/// again. Movement only (never hidden, so text is readable and
/// reachable from the first frame) and off with reduced motion.
class AheadEntrance extends StatefulWidget {
  const AheadEntrance({required this.child, this.order = 0, super.key});

  final Widget child;

  /// Position in the stagger: 0 moves first.
  final int order;

  @override
  State<AheadEntrance> createState() => _AheadEntranceState();
}

class _AheadEntranceState extends State<AheadEntrance>
    with SingleTickerProviderStateMixin {
  static const _step = 45;
  static const _length = 460;

  late final int _delay = widget.order.clamp(0, 6) * _step;
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Duration(milliseconds: _delay + _length),
  );
  late final Animation<double> _offset = Tween<double>(begin: 28, end: 0)
      .animate(
        CurvedAnimation(
          parent: _controller,
          curve: Interval(
            _delay / (_delay + _length),
            1,
            curve: const Cubic(0.16, 1, 0.3, 1),
          ),
        ),
      );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Lazy lists rebuild rows that scroll back into view; those must not
    // slide under the finger again, so only animate at the top of a list.
    final scroll = context.findAncestorStateOfType<ScrollableState>();
    final scrolled =
        scroll != null &&
        scroll.position.hasPixels &&
        // Not known yet during a list's first layout: that is a first show.
        scroll.position.hasContentDimensions &&
        scroll.position.pixels > scroll.position.minScrollExtent;
    if (scrolled || (MediaQuery.maybeDisableAnimationsOf(context) ?? false)) {
      _controller.value = 1;
    } else {
      unawaited(_controller.forward());
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _offset,
    builder: (context, child) =>
        Transform.translate(offset: Offset(0, _offset.value), child: child),
    child: widget.child,
  );
}
