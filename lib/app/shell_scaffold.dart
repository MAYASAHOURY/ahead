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
    return Scaffold(
      // Content scrolls under the glass tab bar.
      extendBody: true,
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
      bottomNavigationBar: _GlassTabBar(
        selectedIndex: navigationShell.currentIndex,
        count: 5,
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
          minimum: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: DecoratedBox(
                decoration: ShapeDecoration(
                  shape: const StadiumBorder(),
                  shadows: palette.shadow(AheadTone.neutral),
                ),
                child: ClipPath(
                  clipper: const ShapeBorderClipper(shape: StadiumBorder()),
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
