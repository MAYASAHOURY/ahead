import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/app/app.dart';
import 'package:ahead/app/planned_screen.dart';
import 'package:ahead/app/routes.dart';
import 'package:ahead/data/app_dependencies.dart';
import 'package:ahead/data/fake/fake.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/lecture_mode/lecture_mode_screen.dart';
import 'package:ahead/features/my_day/my_day_screen.dart';

import '../../helpers/pump_he.dart';
import 'lecture_mode_test_helpers.dart';

/// The demo app, signed in as Noa, on the device clock. The demo always has
/// a lecture on, so lecture mode can be shown at any hour.
AppDependencies signedInDemo() {
  final demo = AppDependencies.demo(latency: Duration.zero);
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
    lectureMode: demo.lectureMode,
    practice: demo.practice,
    notifications: demo.notifications,
  );
}

Future<void> pumpApp(
  WidgetTester tester, {
  String initialLocation = AppRoutes.myDay,
}) async {
  usePhoneView(tester);
  await tester.pumpWidget(
    AheadApp(dependencies: signedInDemo(), initialLocation: initialLocation),
  );
  await tester.pumpAndSettle();
}

Finder title(String text) =>
    find.descendant(of: find.byType(AppBar), matching: find.text(text));

/// S-8 in the integrated app (NFR-12: ≤ 2 taps from My Day).
void main() {
  testWidgets('My Day → lecture mode in 1 tap; mark, undo, explanations', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.byType(MyDayScreen), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('my-day.open-lecture-mode')));
    await tester.pumpAndSettle();
    expect(find.byType(LectureModeScreen), findsOneWidget);
    expect(find.byType(PlannedScreen), findsNothing);
    expect(title(he.screenLectureMode), findsOneWidget);

    await tester.tap(find.byKey(markKey));
    await tester.pump();
    expect(inSnackBar(he.lectureModeMarked(1)), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byKey(undoKey));
    await tester.pump();
    await tester.pump();
    expect(inSnackBar(he.lectureModeUndone(1)), findsOneWidget);

    // "End lecture" is navigation to S-9; "back" returns to the lecture.
    // Scrolled clear of the floating tab bar, as a student would.
    await tester.ensureVisible(find.byKey(practiceKey));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(practiceKey));
    await tester.pumpAndSettle();
    expect(title(he.screenPractice), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(LectureModeScreen), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(MyDayScreen), findsOneWidget);
  });

  testWidgets('/lecture-mode opens the real screen; "back" goes home', (
    tester,
  ) async {
    await pumpApp(tester, initialLocation: AppRoutes.lectureMode);
    expect(find.byType(LectureModeScreen), findsOneWidget);
    expect(find.byKey(markKey), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.byType(MyDayScreen), findsOneWidget);
  });
}
