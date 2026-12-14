import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/app/app.dart';
import 'package:ahead/app/planned_screen.dart';
import 'package:ahead/app/routes.dart';

import '../helpers/pump_he.dart';

/// Bottom tabs, in reading order (right to left in Hebrew).
const _tabs = ['בית', 'לוח', 'קורסים', 'מטלות', 'עוד'];

Finder _tab(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Finder _screenTitle(String title) =>
    find.descendant(of: find.byType(AppBar), matching: find.text(title));

/// One tap on a bottom tab, a list row, or an icon button with a tooltip.
sealed class _Tap {
  const _Tap();
  Finder get finder;
}

class _TabTap extends _Tap {
  const _TabTap(this.label);
  final String label;
  @override
  Finder get finder => _tab(label);
}

class _RowTap extends _Tap {
  const _RowTap(this.text);
  final String text;
  @override
  Finder get finder => find.widgetWithText(ListTile, text);
}

class _TooltipTap extends _Tap {
  const _TooltipTap(this.tooltip);
  final String tooltip;
  @override
  Finder get finder => find.byTooltip(tooltip);
}

/// Screens outside the Sprint 01 demo: they say "planned for next sprint".
const _planned = {'S-3', 'S-6', 'S-8', 'S-9'};

/// Every PRD screen: how to reach it from My Day, and its title.
const _screens = <({String id, String title, List<_Tap> taps})>[
  (
    id: 'S-1',
    title: 'כניסה וחיבור מערכות',
    taps: [_TabTap('עוד'), _RowTap('כניסה וחיבור מערכות')],
  ),
  (id: 'S-2', title: 'היום שלי', taps: []),
  (id: 'S-3', title: 'לוח שנה', taps: [_TabTap('לוח')]),
  (
    id: 'S-4',
    title: 'דף קורס',
    taps: [_TabTap('קורסים'), _RowTap('קורס לדוגמה')],
  ),
  (id: 'S-5', title: 'מטלות', taps: [_TabTap('מטלות')]),
  (id: 'S-6', title: 'התראות', taps: [_TooltipTap('התראות')]),
  (id: 'S-7', title: 'סיכום לפני הרצאה', taps: [_RowTap('סיכום לפני הרצאה')]),
  (id: 'S-8', title: 'מצב הרצאה', taps: [_RowTap('מצב הרצאה')]),
  (id: 'S-9', title: 'הסבר ותרגול', taps: [_RowTap('הסבר ותרגול')]),
  (
    id: 'S-10',
    title: 'הגדרות ופרטיות',
    taps: [_TabTap('עוד'), _RowTap('הגדרות ופרטיות')],
  ),
];

Future<void> _pumpApp(
  WidgetTester tester, {
  String initialLocation = AppRoutes.myDay,
}) async {
  usePhoneView(tester);
  await tester.pumpWidget(AheadApp(initialLocation: initialLocation));
  await tester.pumpAndSettle();
}

void main() {
  group('shell in Hebrew', () {
    testWidgets('lays out right-to-left with the five tabs in order', (
      tester,
    ) async {
      await _pumpApp(tester);

      final context = tester.element(find.byType(NavigationBar));
      expect(Directionality.of(context), TextDirection.rtl);
      for (final label in _tabs) {
        expect(_tab(label), findsOneWidget);
      }
      // In RTL the first tab (בית) is on the right, the last (עוד) on the left.
      final xs = [for (final l in _tabs) tester.getCenter(_tab(l)).dx];
      for (var i = 1; i < xs.length; i++) {
        expect(
          xs[i],
          lessThan(xs[i - 1]),
          reason: '${_tabs[i]} is left of ${_tabs[i - 1]}',
        );
      }
      final bar = tester.widget<NavigationBar>(find.byType(NavigationBar));
      expect(bar.selectedIndex, 0);
    });

    testWidgets('each tab opens its screen and keeps the bar', (tester) async {
      await _pumpApp(tester);
      const titles = {
        'לוח': 'לוח שנה',
        'קורסים': 'הקורסים שלי',
        'מטלות': 'מטלות',
        'עוד': 'עוד',
        'בית': 'היום שלי',
      };
      for (final MapEntry(key: tab, value: title) in titles.entries) {
        await tester.tap(_tab(tab));
        await tester.pumpAndSettle();
        expect(_screenTitle(title), findsOneWidget, reason: 'tab $tab');
        expect(find.byType(NavigationBar), findsOneWidget);
      }
    });

    for (final screen in _screens) {
      testWidgets(
        '${screen.id} is reachable in ${screen.taps.length} tap(s) from My Day',
        (tester) async {
          expect(screen.taps.length, lessThanOrEqualTo(2), reason: 'NFR-12');
          await _pumpApp(tester);
          for (final tap in screen.taps) {
            await tester.tap(tap.finder);
            await tester.pumpAndSettle();
          }
          expect(_screenTitle(screen.title), findsOneWidget);
          expect(
            find.byType(PlannedScreen),
            _planned.contains(screen.id) ? findsOneWidget : findsNothing,
          );
        },
      );
    }

    testWidgets('back from a nested screen returns to its tab', (tester) async {
      await _pumpApp(tester, initialLocation: AppRoutes.course('sample'));
      expect(_screenTitle('דף קורס'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(_screenTitle('הקורסים שלי'), findsOneWidget);
    });

    testWidgets('tabs keep their own stack', (tester) async {
      await _pumpApp(tester);
      await tester.tap(_tab('קורסים'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(ListTile, 'קורס לדוגמה'));
      await tester.pumpAndSettle();

      await tester.tap(_tab('בית'));
      await tester.pumpAndSettle();
      await tester.tap(_tab('קורסים'));
      await tester.pumpAndSettle();
      expect(_screenTitle('דף קורס'), findsOneWidget);

      // Tapping the active tab again returns to its first screen.
      await tester.tap(_tab('קורסים'));
      await tester.pumpAndSettle();
      expect(_screenTitle('הקורסים שלי'), findsOneWidget);
    });
  });

  group('shell accessibility (NFR-8)', () {
    for (final location in [AppRoutes.myDay, AppRoutes.more]) {
      testWidgets('$location meets tap-target, label and contrast guidelines', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await _pumpApp(tester, initialLocation: location);

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }

    testWidgets('notifications icon has a Hebrew screen-reader label', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pumpApp(tester);
      expect(
        tester.getSemantics(find.byTooltip('התראות')),
        matchesSemantics(
          tooltip: 'התראות',
          isButton: true,
          hasTapAction: true,
          hasFocusAction: true,
          isFocusable: true,
          hasEnabledState: true,
          isEnabled: true,
        ),
      );
      handle.dispose();
    });

    testWidgets('My Day renders at 200% text scale without overflow', (
      tester,
    ) async {
      useTextScale(tester, 2);
      await _pumpApp(tester);
      expect(tester.takeException(), isNull);
      expect(_screenTitle('היום שלי'), findsOneWidget);
    });
  });
}
