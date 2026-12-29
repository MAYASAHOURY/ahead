import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/app/app.dart';
import 'package:ahead/features/assignments/assignments_screen.dart';

import '../../helpers/pump_he.dart';
import '../my_day/my_day_navigation_test.dart' show signedInDemo;
import 'assignments_screen_test.dart' show he;

Finder tab(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

/// S-5 is one tap from My Day (US-D2-4, NFR-12).
void main() {
  Future<void> pumpApp(WidgetTester tester) async {
    usePhoneView(tester);
    await tester.pumpWidget(AheadApp(dependencies: signedInDemo()));
    await tester.pumpAndSettle();
  }

  testWidgets('1 tap: the "מטלות" tab opens the real assignments screen', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(tab(he.navAssignments));
    await tester.pumpAndSettle();
    expect(find.byType(AssignmentsScreen), findsOneWidget);
    expect(find.byType(AssignmentRow), findsNWidgets(3));
  });

  testWidgets('the "ביטול" SnackBar stays on S-5: not on other tabs', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(tab(he.navAssignments));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.widgetWithText(AssignmentRow, 'מטלה 2'),
        matching: find.byType(Checkbox),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text(he.assignmentsUndo), findsOneWidget);

    // Switching tabs leaves the message behind.
    await tester.tap(tab(he.navHome));
    await tester.pumpAndSettle();
    expect(find.text(he.assignmentsUndo), findsNothing);

    // Back on S-5 after its duration: it has closed.
    await tester.pump(const Duration(seconds: 5));
    await tester.tap(tab(he.navAssignments));
    await tester.pumpAndSettle();
    expect(find.text(he.assignmentsUndo), findsNothing);
  });

  testWidgets('1 tap: "לכל המטלות" on My Day opens it too', (tester) async {
    await pumpApp(tester);
    // Below the fold on a small phone while a lecture is live: scroll first.
    final link = find.text(he.myDayAllAssignments);
    await tester.ensureVisible(link);
    await tester.pumpAndSettle();
    await tester.tap(link);
    await tester.pumpAndSettle();
    expect(find.byType(AssignmentsScreen), findsOneWidget);
  });
}
