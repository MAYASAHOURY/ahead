import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/app/app.dart';
import 'package:ahead/app/routes.dart';
import 'package:ahead/data/app_dependencies.dart';
import 'package:ahead/data/fake/fake.dart';
import 'package:ahead/features/assignments/assignments_screen.dart';
import 'package:ahead/features/lecture_mode/lecture_mode_screen.dart';
import 'package:ahead/features/lecture_prep/lecture_prep_screen.dart';
import 'package:ahead/features/my_day/my_day_screen.dart';
import 'package:ahead/features/notifications/notifications_screen.dart';
import 'package:ahead/features/practice/practice_screen.dart';

import '../../helpers/pump_he.dart';
import '../auth/auth_test_helpers.dart' show testEmail, testPassword;
import 'notifications_test_helpers.dart' show he, tile, dotOf, markAllKey;

/// The demo app on the device clock, with a new account signed up through
/// its own sign-in, as in the app: every repository, settings (S-10)
/// included, belongs to that account, and what was read starts empty in
/// every test. Noa's demo has two unread notifications: the moved deadline
/// of "מטלה 2" and "ההסבר מוכן" for last week's lecture 5 (its summary's
/// notification is already read).
Future<void> pumpApp(
  WidgetTester tester, {
  String initialLocation = AppRoutes.myDay,
}) async {
  usePhoneView(tester);
  final demo = AppDependencies.demo(latency: Duration.zero);
  // The fake's delay is a real timer, outside the test's fake clock.
  await tester.runAsync(
    () => demo.auth.signUpWithEmail(
      name: 'נועה',
      email: testEmail,
      password: testPassword,
    ),
  );
  expect(demo.auth.currentUser, isNotNull);
  await tester.pumpWidget(
    AheadApp(dependencies: demo, initialLocation: initialLocation),
  );
  await tester.pumpAndSettle();
}

Finder tab(String label) =>
    find.descendant(of: find.byType(NavigationBar), matching: find.text(label));

/// The switch row titled [title] on the settings screen (S-10).
Finder switchRow(String title) =>
    find.ancestor(of: find.text(title), matching: find.byType(SwitchListTile));

const openKey = ValueKey('notifications.open');
const badgeKey = ValueKey('notifications.badge');

Finder badgeShows(int count) =>
    find.descendant(of: find.byKey(badgeKey), matching: find.text('$count'));

String explanationReady(String lectureId) =>
    FakeNotificationsRepository.explanationReadyIdOf(lectureId);

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> back(WidgetTester tester) async {
  await tester.tap(find.byType(BackButton));
  await tester.pumpAndSettle();
}

/// S-6 in the integrated app: from the bell on My Day, to what each
/// notification is about, and back.
void main() {
  testWidgets('bell → "ההסבר מוכן" → lecture 5\'s explanations; badge drops', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(badgeShows(2), findsOneWidget);

    await tester.tap(find.byKey(openKey));
    await tester.pumpAndSettle();
    expect(find.byType(NotificationsScreen), findsOneWidget);
    final ds5 = tile(explanationReady('lecture-ds-5'));
    expect(
      find.descendant(
        of: ds5,
        matching: find.text(he.notificationsTitleExplanationReady),
      ),
      findsOneWidget,
    );
    expect(dotOf(explanationReady('lecture-ds-5')), findsOneWidget);

    await tapAndSettle(tester, ds5);
    expect(
      tester.widget<PracticeScreen>(find.byType(PracticeScreen)).lectureId,
      'lecture-ds-5',
    );

    // Back: S-6, the notification read; back again: My Day, one fewer.
    await back(tester);
    expect(find.byType(NotificationsScreen), findsOneWidget);
    expect(dotOf(explanationReady('lecture-ds-5')), findsNothing);
    await back(tester);
    expect(find.byType(MyDayScreen), findsOneWidget);
    expect(badgeShows(1), findsOneWidget);
  });

  testWidgets('a summary → S-7 of lecture 7; a moved deadline → assignments', (
    tester,
  ) async {
    await pumpApp(tester, initialLocation: AppRoutes.notifications);
    expect(find.byType(NotificationsScreen), findsOneWidget);

    await tapAndSettle(tester, tile('notification-summary-ready'));
    expect(
      tester
          .widget<LecturePrepScreen>(find.byType(LecturePrepScreen))
          .lectureId,
      'lecture-ds-7',
    );
    await back(tester);
    expect(find.byType(NotificationsScreen), findsOneWidget);

    await tapAndSettle(tester, tile('notification-deadline-moved'));
    expect(find.byType(AssignmentsScreen), findsOneWidget);
  });

  testWidgets('"לסמן הכול כנקרא" → no badge on the bell', (tester) async {
    await pumpApp(tester);
    await tester.tap(find.byKey(openKey));
    await tester.pumpAndSettle();

    await tapAndSettle(tester, find.byKey(markAllKey));
    expect(
      find.byKey(const ValueKey('notifications.unread-dot')),
      findsNothing,
    );
    expect(find.text(he.notificationsUnreadCount(0)), findsOneWidget);

    await back(tester);
    expect(find.byKey(badgeKey), findsNothing);
    expect(find.byTooltip(he.myDayNotifications(0)), findsOneWidget);
  });

  testWidgets('a type switched off in settings is not shown or counted', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(badgeShows(2), findsOneWidget);

    // "עוד" → settings: Moodle changes and summaries off (FR-15).
    await tapAndSettle(tester, tab(he.navMore));
    await tapAndSettle(tester, find.text(he.screenSettings));
    await tapAndSettle(tester, switchRow(he.settingsNotifyMoodleChanges));
    await tapAndSettle(tester, switchRow(he.settingsNotifySummaryReady));
    expect(
      tester
          .widget<SwitchListTile>(switchRow(he.settingsNotifyMoodleChanges))
          .value,
      isFalse,
    );

    // Home: the moved deadline isn't counted, and S-6 shows neither it nor
    // the summary. "ההסבר מוכן" has no switch, so it stays.
    await tapAndSettle(tester, tab(he.navHome));
    expect(badgeShows(1), findsOneWidget);
    await tester.tap(find.byKey(openKey));
    await tester.pumpAndSettle();
    expect(tile('notification-deadline-moved'), findsNothing);
    expect(tile('notification-summary-ready'), findsNothing);
    expect(tile(explanationReady('lecture-ds-5')), findsOneWidget);
    expect(find.text(he.notificationsUnreadCount(1)), findsOneWidget);

    // Moodle changes on again: the moved deadline is back, still unread.
    await back(tester);
    await tapAndSettle(tester, tab(he.navMore));
    await tapAndSettle(tester, switchRow(he.settingsNotifyMoodleChanges));
    await tapAndSettle(tester, tab(he.navHome));
    expect(badgeShows(2), findsOneWidget);
    await tester.tap(find.byKey(openKey));
    await tester.pumpAndSettle();
    expect(tile('notification-deadline-moved'), findsOneWidget);
    expect(dotOf('notification-deadline-moved'), findsOneWidget);
    expect(tile('notification-summary-ready'), findsNothing);
  });

  testWidgets('a mark in lecture mode → "ההסבר מוכן" → lecture 6', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(badgeShows(2), findsOneWidget);

    // "לא הבנתי" in the live lecture (Data Structures 6), then home.
    await tester.tap(find.byKey(const ValueKey('my-day.open-lecture-mode')));
    await tester.pumpAndSettle();
    expect(find.byType(LectureModeScreen), findsOneWidget);
    await tester.tap(find.byKey(const ValueKey('lecture-mode.mark-button')));
    await tester.pumpAndSettle();
    await back(tester);
    expect(find.byType(MyDayScreen), findsOneWidget);

    // Its explanation is ready, so its notification arrives: the badge
    // counts it without reopening anything.
    for (var i = 0; i < 15 && badgeShows(3).evaluate().isEmpty; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(badgeShows(3), findsOneWidget);

    await tester.tap(find.byKey(openKey));
    await tester.pumpAndSettle();
    final ds6 = tile(explanationReady('lecture-ds-6'));
    expect(ds6, findsOneWidget);
    // The newest, at the top.
    expect(
      tester.getTopLeft(ds6).dy,
      lessThan(tester.getTopLeft(tile('notification-deadline-moved')).dy),
    );
    expect(
      find.descendant(of: ds6, matching: find.text(he.notificationsTimeNow)),
      findsOneWidget,
    );

    await tapAndSettle(tester, ds6);
    expect(
      tester.widget<PracticeScreen>(find.byType(PracticeScreen)).lectureId,
      'lecture-ds-6',
    );
    expect(find.text(he.practiceMarkedCount(1)), findsOneWidget);
  });
}
