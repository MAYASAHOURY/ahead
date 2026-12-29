import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_tokens.dart';
import 'package:ahead/core/widgets/widgets.dart';

/// Bottom navigation shell: בית · לוח · קורסים · מטלות · עוד.
/// Each tab keeps its own navigation stack (StatefulShellRoute).
class ShellScaffold extends StatelessWidget {
  const ShellScaffold({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _ShellLayout(
      body: Builder(
        builder: (context) {
          // Tell the tabs' own scaffolds how tall the bar is, so their
          // floating messages appear above it, not behind it.
          final media = MediaQuery.of(context);
          return MediaQuery(
            data: media.copyWith(
              viewPadding: media.viewPadding.copyWith(
                bottom: media.padding.bottom,
              ),
            ),
            child: navigationShell,
          );
        },
      ),
      bar: _GlassTabBar(
        selectedIndex: navigationShell.currentIndex,
        count: 5,
        child: _FittedTabLabels(
          labels: [
            l10n.navHome,
            l10n.navCalendar,
            l10n.navCourses,
            l10n.navAssignments,
            l10n.navMore,
          ],
          child: NavigationBar(
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: (index) => navigationShell.goBranch(
              index,
              // Tapping the current tab again returns to its first screen.
              initialLocation: index == navigationShell.currentIndex,
            ),
            destinations: [
              NavigationDestination(
                icon: const Icon(AheadIcons.home),
                selectedIcon: const Icon(AheadIcons.homeFilled),
                label: l10n.navHome,
              ),
              NavigationDestination(
                icon: const Icon(AheadIcons.calendar),
                label: l10n.navCalendar,
              ),
              NavigationDestination(
                icon: const Icon(AheadIcons.courses),
                selectedIcon: const Icon(AheadIcons.coursesFilled),
                label: l10n.navCourses,
              ),
              NavigationDestination(
                icon: const Icon(AheadIcons.assignments),
                selectedIcon: const Icon(AheadIcons.assignmentsFilled),
                label: l10n.navAssignments,
              ),
              NavigationDestination(
                icon: const Icon(AheadIcons.more),
                selectedIcon: const Icon(AheadIcons.moreFilled),
                label: l10n.navMore,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Content scrolls under the glass tab bar, except while the keyboard is
/// open: then the body stops at the keyboard, so a focused field scrolls into
/// view above it instead of behind it. Only this small widget rebuilds while
/// the keyboard moves; the bar and the tabs do not.
class _ShellLayout extends StatelessWidget {
  const _ShellLayout({required this.body, required this.bar});

  final Widget body;
  final Widget bar;

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: MediaQuery.viewInsetsOf(context).bottom == 0,
    body: body,
    bottomNavigationBar: bar,
  );
}

/// Keeps every tab label on one line: on a narrow screen, or with a long
/// translation such as "Assignments", the labels get a smaller font (never
/// below 9 px) instead of breaking inside a word.
class _FittedTabLabels extends StatelessWidget {
  const _FittedTabLabels({required this.labels, required this.child});

  final List<String> labels;
  final Widget child;

  static const _minFontSize = 9.0;

  @override
  Widget build(BuildContext context) {
    final theme = NavigationBarTheme.of(context);
    final base = theme.labelTextStyle?.resolve(const {});
    final fontSize = base?.fontSize;
    if (base == null || fontSize == null) return child;
    final tabWidth = _GlassTabBar.barWidth(context) / labels.length;
    final painter = TextPainter(
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    );
    // The selected label can be styled differently, so measure it too.
    final selected = theme.labelTextStyle?.resolve(const {
      WidgetState.selected,
    });
    var widest = 0.0;
    for (final style in [base, ?selected]) {
      for (final label in labels) {
        painter
          ..text = TextSpan(text: label, style: style)
          ..layout();
        if (painter.width > widest) widest = painter.width;
      }
    }
    painter.dispose();
    // A little room so the label never touches its neighbour.
    final room = tabWidth - 6;
    if (widest <= room) return child;
    final fitted = (fontSize * room / widest).clamp(_minFontSize, fontSize);
    return NavigationBarTheme(
      data: theme.copyWith(
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) =>
              theme.labelTextStyle?.resolve(states)?.copyWith(fontSize: fitted),
        ),
      ),
      child: child,
    );
  }
}

/// A floating frosted capsule around the tab bar, with a soft highlight that
/// slides to the selected tab. Looks only: taps, labels and semantics are
/// the [NavigationBar]'s own. This is the app's single live blur, kept to one
/// small area so it stays affordable on low-memory phones.
class _GlassTabBar extends StatelessWidget {
  const _GlassTabBar({
    required this.selectedIndex,
    required this.count,
    required this.child,
  });

  final int selectedIndex;
  final int count;
  final Widget child;

  static const _inset = 5.0;

  /// Side margin around the capsule: tighter on very narrow phones, so the
  /// tab labels keep their room.
  static double margin(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 360 ? 8 : 16;
  static const _maxWidth = 440.0;

  /// The width the tabs share inside the capsule.
  static double barWidth(BuildContext context) {
    final outer =
        MediaQuery.sizeOf(context).width -
        MediaQuery.paddingOf(
          context,
        ).horizontal.clamp(2 * margin(context), double.infinity);
    return outer.clamp(0, _maxWidth) - 2 * _inset;
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final theme = Theme.of(context);
    final light = theme.brightness == Brightness.light;
    final still = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    final slot = selectedIndex / (count - 1) * 2 - 1;
    return Stack(
      children: [
        // Content dissolves into the page before it reaches the bar.
        Positioned.fill(
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    theme.colorScheme.surface.withValues(alpha: 0),
                    theme.colorScheme.surface.withValues(alpha: 1),
                  ],
                  stops: const [0, 0.7],
                ),
              ),
            ),
          ),
        ),
        SafeArea(
          top: false,
          minimum: EdgeInsets.fromLTRB(
            margin(context),
            12,
            margin(context),
            12,
          ),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxWidth),
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: const StadiumBorder(),
                  shadows: palette.shadow(AheadTone.neutral),
                ),
                // A rounded-rectangle clip is cheaper than a path clip and
                // gives the same capsule.
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                    child: DecoratedBox(
                      decoration: ShapeDecoration(
                        shape: StadiumBorder(
                          side: BorderSide(
                            color: Colors.white.withValues(
                              alpha: light ? 0.9 : 0.1,
                            ),
                          ),
                        ),
                        color: theme.colorScheme.surfaceContainerLow.withValues(
                          alpha: 0.78,
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Padding(
                              padding: const EdgeInsets.all(_inset),
                              child: AnimatedAlign(
                                alignment: AlignmentDirectional(slot, 0),
                                duration: Duration(
                                  milliseconds: still ? 0 : 420,
                                ),
                                curve: const Cubic(0.2, 1.1, 0.3, 1),
                                child: FractionallySizedBox(
                                  widthFactor: 1 / count,
                                  heightFactor: 1,
                                  child: DecoratedBox(
                                    decoration: ShapeDecoration(
                                      shape: const StadiumBorder(),
                                      color: light
                                          ? palette.blush
                                          : theme
                                                .colorScheme
                                                .secondaryContainer,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: _inset,
                            ),
                            child: child,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
