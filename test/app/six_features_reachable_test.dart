import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/app/app.dart';
import 'package:ahead/app/more_screen.dart';
import 'package:ahead/app/planned_screen.dart';
import 'package:ahead/app/routes.dart';
import 'package:ahead/data/app_dependencies.dart';
import 'package:ahead/features/assignments/assignments_screen.dart';
import 'package:ahead/features/auth/sign_in_screen.dart';
import 'package:ahead/features/courses/connect_moodle_screen.dart';
import 'package:ahead/features/courses/my_courses_screen.dart';
import 'package:ahead/features/lecture_prep/lecture_prep_screen.dart';
import 'package:ahead/features/my_day/my_day_screen.dart';
import 'package:ahead/features/my_day/my_day_sections.dart';
import 'package:ahead/features/settings/settings_screen.dart';

import '../features/auth/auth_test_helpers.dart';
import '../helpers/pump_he.dart';

Finder _tab(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

Finder _title(String text) =>
    find.descendant(of: find.byType(AppBar), matching: find.text(text));

Future<void> _tapAndSettle(WidgetTester tester, Finder finder) async {
  await tapVisible(tester, finder);
  await tester.pumpAndSettle();
}

/// The whole demo app, wired by the central router: a new student signs up
/// and reaches all six Sprint 01 features (M1, M2, M3, D1, D2, D3), each
/// within 2 taps of My Day (NFR-12). Real screens, not placeholders.
void main() {
  testWidgets('all six features are reachable in the demo app', (tester) async {
    usePhoneView(tester);
    final deps = AppDependencies.demo(latency: Duration.zero);
    await tester.pumpWidget(AheadApp(dependencies: deps));
    await tester.pumpAndSettle();

    // M1: signed out, the app opens on sign-in; sign up as Noa.
    expect(find.byType(SignInScreen), findsOneWidget);
    await _tapAndSettle(tester, find.text(he.authGoToSignUp));
    await enter(tester, he.authNameLabel, 'נועה');
    await enter(tester, he.authEmailLabel, testEmail);
    await enter(tester, he.authPasswordLabel, testPassword);
    await enter(tester, he.authConfirmPasswordLabel, testPassword);
    await _tapAndSettle(tester, primaryButton(he.authSignUpAction));

    // D1: home is the real My Day.
    expect(find.byType(MyDayScreen), findsOneWidget);
    expect(find.byType(PlannedScreen), findsNothing);

    // D3: 1 tap, the next lecture's summary; back returns to My Day.
    await _tapAndSettle(tester, find.byType(NextLectureCard));
    expect(find.byType(LecturePrepScreen), findsOneWidget);
    await _tapAndSettle(tester, find.byType(BackButton));
    expect(find.byType(MyDayScreen), findsOneWidget);

    // D2: 1 tap, the assignments tab.
    await _tapAndSettle(tester, _tab(he.navAssignments));
    expect(find.byType(AssignmentsScreen), findsOneWidget);

    // M2: 1 tap to my courses, 2 to connect Moodle.
    await _tapAndSettle(tester, _tab(he.navCourses));
    expect(find.byType(MyCoursesScreen), findsOneWidget);
    await _tapAndSettle(tester, find.text(he.coursesConnectAction).last);
    expect(find.byType(ConnectMoodleScreen), findsOneWidget);

    // M3: 2 taps, "עוד" → settings and privacy.
    await _tapAndSettle(tester, _tab(he.navMore));
    expect(find.byType(MoreScreen), findsOneWidget);
    await _tapAndSettle(tester, find.text(he.screenSettings));
    expect(find.byType(SettingsScreen), findsOneWidget);

    // M1: sign out from "עוד" returns to sign-in.
    await _tapAndSettle(tester, _tab(he.navMore));
    await _tapAndSettle(tester, _tab(he.navMore));
    await _tapAndSettle(tester, find.text(he.authSignOut));
    expect(deps.auth.currentUser, isNull);
    expect(find.byType(SignInScreen), findsOneWidget);
  });

  group('screens outside the Sprint 01 demo say "planned for next sprint"', () {
    for (final (route, title) in [
      (AppRoutes.calendar, 'לוח שנה'),
      // S-8 lecture mode is real since F1 (test/features/lecture_mode), S-9
      // practice since F2 (test/features/practice) and S-6 notifications
      // since F3 (test/features/notifications).
    ]) {
      testWidgets(route, (tester) async {
        usePhoneView(tester);
        final deps = AppDependencies.demo(latency: Duration.zero);
        // Signed in before the app starts. The fake's delay is a real
        // timer, so it runs outside the test's fake clock.
        await tester.runAsync(
          () => deps.auth.signUpWithEmail(
            name: 'נועה',
            email: testEmail,
            password: testPassword,
          ),
        );
        expect(deps.auth.currentUser, isNotNull);
        await tester.pumpWidget(
          AheadApp(dependencies: deps, initialLocation: route),
        );
        await tester.pumpAndSettle();

        expect(_title(title), findsOneWidget);
        expect(find.byType(PlannedScreen), findsOneWidget);
        expect(find.text('מתוכנן לספרינט הבא'), findsOneWidget);
        expect(find.byType(NavigationBar), findsOneWidget);
      });
    }

    testWidgets('"עוד" with real dependencies meets NFR-8 guidelines', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      usePhoneView(tester);
      final deps = AppDependencies.demo(latency: Duration.zero);
      await tester.runAsync(
        () => deps.auth.signUpWithEmail(
          name: 'נועה',
          email: testEmail,
          password: testPassword,
        ),
      );
      await tester.pumpWidget(
        AheadApp(dependencies: deps, initialLocation: AppRoutes.more),
      );
      await tester.pumpAndSettle();

      expect(find.byType(MoreScreen), findsOneWidget);
      expect(find.text(he.screenSettings), findsOneWidget);
      expect(find.text(he.authSignOut), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });

    testWidgets('the calendar tab, at 200% text, meets NFR-8 guidelines', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      usePhoneView(tester);
      useTextScale(tester, 2);
      await tester.pumpWidget(
        const AheadApp(initialLocation: AppRoutes.calendar),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('מתוכנן לספרינט הבא'), findsOneWidget);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  });
}
