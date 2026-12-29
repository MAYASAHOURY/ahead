import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/app/app.dart';
import 'package:ahead/app/planned_screen.dart';
import 'package:ahead/core/widgets/widgets.dart';

import '../helpers/pump_he.dart';

/// The shell's own Scaffold: the one that holds the tab bar.
Scaffold _shell(WidgetTester tester) => tester.widget<Scaffold>(
  find.byWidgetPredicate((w) => w is Scaffold && w.bottomNavigationBar != null),
);

/// Regression checks for the release review of the redesign (PR #48).
void main() {
  testWidgets('a phone set to dark mode still gets the light design', (
    tester,
  ) async {
    usePhoneView(tester);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(const AheadApp());
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(NavigationBar));
    expect(Theme.of(context).brightness, Brightness.light);
  });

  testWidgets('with the keyboard open, tab content stops at the keyboard', (
    tester,
  ) async {
    usePhoneView(tester);
    await tester.pumpWidget(const AheadApp());
    await tester.pumpAndSettle();
    // Normally the content scrolls under the floating glass bar.
    expect(_shell(tester).extendBody, isTrue);

    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();
    // A focused field must not be scrolled to a spot behind the keyboard.
    expect(_shell(tester).extendBody, isFalse);
  });

  testWidgets('a whole-screen empty state scrolls at 200% text on a small '
      'phone', (tester) async {
    usePhoneView(tester, size: const Size(320, 480));
    useTextScale(tester, 2);
    await pumpScreenHe(tester, const PlannedScreen(title: 'לוח'));
    await tester.pump(const Duration(seconds: 1));

    expect(tester.takeException(), isNull);
    expect(
      find.descendant(
        of: find.byType(AheadEmptyState),
        matching: find.byType(Scrollable),
      ),
      findsOneWidget,
    );
  });
}
