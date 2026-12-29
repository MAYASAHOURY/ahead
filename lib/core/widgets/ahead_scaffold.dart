import 'package:flutter/material.dart';

import 'package:ahead/core/theme/app_tokens.dart';

/// Every screen's frame: a soft glow of [glow] behind the top of the page, a
/// top bar and the content in one comfortable column (centred on tablets and
/// in the browser).
///
/// Tab roots use a [large] title; screens opened from them use a compact
/// centred one, so the level is clear at a glance.
class AheadScaffold extends StatelessWidget {
  const AheadScaffold({
    required this.title,
    required this.body,
    this.large = false,
    this.leading,
    this.actions,
    this.glow = AheadTone.blush,
    super.key,
  });

  final String title;
  final Widget body;
  final bool large;
  final Widget? leading;
  final List<Widget>? actions;
  final AheadTone glow;

  /// Widest comfortable reading column.
  static const double maxWidth = 620;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final theme = Theme.of(context);
    return ColoredBox(
      color: theme.colorScheme.surface,
      child: Stack(
        children: [
          if (theme.brightness == Brightness.light)
            Positioned.fill(child: _Glow(tone: glow)),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxWidth),
              child: Scaffold(
                backgroundColor: Colors.transparent,
                appBar: AppBar(
                  leading: leading,
                  toolbarHeight: large ? 68 : null,
                  centerTitle: large ? false : null,
                  titleSpacing: large ? 20 : null,
                  titleTextStyle: large
                      ? theme.textTheme.displaySmall?.copyWith(
                          fontSize: 34,
                          height: 1.15,
                          color: palette.ink,
                        )
                      : null,
                  title: Text(title),
                  actions: actions,
                  actionsPadding: const EdgeInsetsDirectional.only(end: 14),
                ),
                // Content scrolls under the floating tab bar; lists add
                // [AheadScrollPadding.scrollEnd] so the last row clears it.
                body: SafeArea(bottom: false, child: body),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bottom padding for scrolling content: clears the floating tab bar or the
/// home indicator, plus breathing room.
extension AheadScrollPadding on BuildContext {
  double get scrollEnd => MediaQuery.paddingOf(this).bottom + tokens.spaceLg;
}

/// Two static radial washes; painted once and cached.
class _Glow extends StatelessWidget {
  const _Glow({required this.tone});

  final AheadTone tone;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final first = palette.tone(tone).background;
    final second = tone == AheadTone.butter ? palette.blush : palette.butter;
    Widget wash(Color color, AlignmentDirectional center, double radius) =>
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: center,
              radius: radius,
              colors: [
                color.withValues(alpha: 0.85),
                color.withValues(alpha: 0.35),
                color.withValues(alpha: 0),
              ],
              stops: const [0, 0.45, 1],
            ),
          ),
          child: const SizedBox.expand(),
        );
    return ExcludeSemantics(
      child: RepaintBoundary(
        child: Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            height: 380,
            child: Stack(
              children: [
                wash(first, const AlignmentDirectional(0.9, -1.1), 0.95),
                wash(second, const AlignmentDirectional(-1.1, -1.2), 0.75),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
