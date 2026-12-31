import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/my_day/my_day_screen.dart';

import '../../helpers/pump_he.dart';
import 'notifications_test_helpers.dart';

const openKey = ValueKey('notifications.open');
const badgeKey = ValueKey('notifications.badge');

/// A day with nothing on it; My Day's own count says 1, so a test can tell
/// where the badge's count comes from.
class OneDay implements MyDayRepository {
  @override
  Stream<Snapshot<MyDay>> watchMyDay() => Stream.value(
    Ready(
      MyDay(
        date: DateTime(2026, 12, 14),
        todayLectures: const [],
        upcomingAssignments: const [],
        newNotifications: [summary],
      ),
      sync: sync,
    ),
  );

  @override
  Future<Result<void>> refresh() async => const Ok(null);
}

/// Pumps My Day with the bell counting from [notifications]; returns how
/// many times the bell was tapped.
Future<List<int>> pumpMyDay(
  WidgetTester tester,
  StubNotifications notifications,
) async {
  usePhoneView(tester);
  addTearDown(notifications.dispose);
  final taps = <int>[0];
  await pumpScreenHe(
    tester,
    MyDayScreen(
      repository: OneDay(),
      notifications: notifications,
      onOpenSummary: (_) {},
      onOpenAssignments: () {},
      onOpenNotifications: () => taps[0]++,
    ),
  );
  await settle(tester);
  return taps;
}

/// The number on the badge.
Finder badgeShows(int count) =>
    find.descendant(of: find.byKey(badgeKey), matching: find.text('$count'));

/// S-6's way in: the bell on My Day, with a badge from
/// `watchUnreadCount` (FR-14, US-5).
void main() {
  testWidgets('the bell counts unread from the notifications', (tester) async {
    final taps = await pumpMyDay(tester, StubNotifications(items: all));
    expect(find.byKey(openKey), findsOneWidget);
    expect(badgeShows(3), findsOneWidget);
    expect(find.byTooltip(he.myDayNotifications(3)), findsOneWidget);

    await tester.tap(find.byKey(openKey));
    expect(taps[0], 1);
  });

  testWidgets('the badge changes at once: read, new, all read', (tester) async {
    final notifications = StubNotifications(items: all);
    await pumpMyDay(tester, notifications);

    await notifications.markRead(summary.id);
    await settle(tester);
    expect(badgeShows(2), findsOneWidget);
    expect(find.byTooltip(he.myDayNotifications(2)), findsOneWidget);

    notifications.add(
      notification(
        'n-new',
        NotificationType.explanationReady,
        at: kNow,
        target: 'lecture-ds-6',
      ),
    );
    await settle(tester);
    expect(badgeShows(3), findsOneWidget);

    await notifications.markAllRead();
    await settle(tester);
    expect(find.byKey(badgeKey), findsNothing);
    expect(find.byTooltip(he.myDayNotifications(0)), findsOneWidget);
  });

  testWidgets('no unread: no badge; the bell still opens S-6', (tester) async {
    final taps = await pumpMyDay(
      tester,
      StubNotifications(items: [explanation]),
    );
    expect(find.byKey(badgeKey), findsNothing);
    expect(find.byTooltip(he.myDayNotifications(0)), findsOneWidget);
    await tester.tap(find.byKey(openKey));
    expect(taps[0], 1);
  });

  testWidgets('the bell meets the tap target and label guidelines', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await pumpMyDay(tester, StubNotifications(items: all));
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    // The count is said once, by the tooltip: the badge is not read out.
    expect(
      tester.getSemantics(find.byKey(openKey)),
      isSemantics(
        tooltip: he.myDayNotifications(3),
        isButton: true,
        hasTapAction: true,
      ),
    );
    expect(find.bySemanticsLabel('3'), findsNothing);
    semantics.dispose();
  });
}
