import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/app/app.dart';
import 'package:ahead/data/app_dependencies.dart';
import 'package:ahead/data/fake/fake.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/my_day/my_day_screen.dart';
import 'package:ahead/features/my_day/my_day_sections.dart';

import '../../helpers/pump_he.dart';
import 'my_day_screen_test.dart' show clock, he;

/// The integrated app on demo data, already signed in as Noa.
AppDependencies signedInDemo() {
  final demo = AppDependencies.demo(clock: clock, latency: Duration.zero);
  return AppDependencies(
    auth: FakeAuthRepository(
      signedInAs: const AppUser(
        id: 'u-noa',
        email: 'noa@example.com',
        name: 'נועה',
      ),
    ),
    connections: demo.connections,
    courses: demo.courses,
    myDay: demo.myDay,
    lectures: demo.lectures,
    assignments: demo.assignments,
    settings: demo.settings,
  );
}

Future<void> pumpApp(WidgetTester tester) async {
  usePhoneView(tester);
  await tester.pumpWidget(AheadApp(dependencies: signedInDemo()));
  await tester.pumpAndSettle();
}

Finder title(String text) =>
    find.descendant(of: find.byType(AppBar), matching: find.text(text));

Finder tab(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

/// Every main action is ≤ 2 taps from My Day (NFR-12, US-D1-6).
void main() {
  testWidgets('home is the real My Day on the shared demo data', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.byType(MyDayScreen), findsOneWidget);
    expect(find.byType(NextLectureCard), findsOneWidget);
  });

  testWidgets('1 tap: next-lecture card → summary (S-7), back → My Day', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(find.byType(NextLectureCard));
    await tester.pumpAndSettle();
    expect(title(he.screenSummary), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(MyDayScreen), findsOneWidget);
  });

  testWidgets('1 tap: "לכל המטלות" → assignments (D2)', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.text(he.myDayAllAssignments));
    await tester.pumpAndSettle();
    expect(title(he.screenAssignments), findsOneWidget);
  });

  testWidgets('1 tap: the bell → notifications (S-6)', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byType(IconButton).first);
    await tester.pumpAndSettle();
    expect(title(he.screenNotifications), findsOneWidget);
  });

  testWidgets('1 tap: courses (M2); 2 taps: more → settings (M3)', (
    tester,
  ) async {
    await pumpApp(tester);
    await tester.tap(tab(he.navCourses));
    await tester.pumpAndSettle();
    expect(title(he.screenCourses), findsOneWidget);

    await tester.tap(tab(he.navMore));
    await tester.pumpAndSettle();
    await tester.tap(find.text(he.screenSettings));
    await tester.pumpAndSettle();
    expect(title(he.screenSettings), findsOneWidget);
  });
}
