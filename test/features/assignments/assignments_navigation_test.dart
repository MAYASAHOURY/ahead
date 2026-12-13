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

  testWidgets('1 tap: "לכל המטלות" on My Day opens it too', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text(he.myDayAllAssignments));
    await tester.pumpAndSettle();
    expect(find.byType(AssignmentsScreen), findsOneWidget);
  });
}
