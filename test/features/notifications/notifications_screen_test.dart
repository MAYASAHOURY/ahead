import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/auth/widgets/demo_mode_notice.dart';
import 'package:ahead/features/notifications/notifications_sections.dart';

import '../../helpers/pump_he.dart';
import 'notifications_test_helpers.dart';

/// A tall view: every tile of the list is built at once.
const Size kTall = Size(360, 2000);

Future<void> checkGuidelines(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  await expectLater(tester, meetsGuideline(textContrastGuideline));
}

/// An explanation that arrived 2 minutes ago, unread.
final AppNotification freshExplanation = notification(
  'n-explanation-6',
  NotificationType.explanationReady,
  at: DateTime(2026, 12, 14, 11, 58),
  text: 'מבני נתונים · הרצאה 6',
  target: 'lecture-ds-6',
);

String labelOf(AppNotification n, String title, String time) =>
    [if (!n.read) he.notificationsUnread, title, n.text, time].join('. ');

void main() {
  group('ready (FR-14, FR-15, US-5)', () {
    testWidgets('newest first: a title per type, the detail, when it came', (
      tester,
    ) async {
      await pumpNotifications(
        tester,
        StubNotifications(items: all),
        size: kTall,
      );

      expect(find.text(he.screenNotifications), findsOneWidget);
      final order = [summary, moved, reminder, explanation];
      for (var i = 1; i < order.length; i++) {
        expect(
          tester.getTopLeft(tile(order[i - 1].id)).dy,
          lessThan(tester.getTopLeft(tile(order[i].id)).dy),
        );
      }

      // The title comes from the type; the text is the detail line.
      for (final (n, title, icon) in [
        (moved, he.notificationsTitleMoodleChange, AheadIcons.deadlineMoved),
        (summary, he.notificationsTitleSummaryReady, AheadIcons.material),
        (reminder, he.notificationsTitleAssignmentDue, AheadIcons.time),
        (
          explanation,
          he.notificationsTitleExplanationReady,
          AheadIcons.summaryReady,
        ),
      ]) {
        expect(inTile(n.id, find.text(title)), findsOneWidget);
        expect(inTile(n.id, find.text(detailOf(n))), findsOneWidget);
        expect(inTile(n.id, find.byIcon(icon)), findsOneWidget);
      }

      expect(
        inTile(summary.id, find.text(he.notificationsTimeMinutes(5))),
        findsOneWidget,
      );
      expect(
        inTile(moved.id, find.text(he.notificationsTimeHours(4))),
        findsOneWidget,
      );
      expect(
        inTile(
          reminder.id,
          find.text(he.notificationsTimeYesterday(ltrIsolate('18:00'))),
        ),
        findsOneWidget,
      );
      // A week ago: the date.
      expect(
        inTile(explanation.id, find.text(ltrIsolate('07.12'))),
        findsOneWidget,
      );

      expect(find.text(he.notificationsUnreadCount(3)), findsOneWidget);
      expect(find.byKey(markAllKey), findsOneWidget);
    });

    testWidgets('unread: a dot and a bold title, not color alone', (
      tester,
    ) async {
      await pumpNotifications(
        tester,
        StubNotifications(items: all),
        size: kTall,
      );
      for (final n in [summary, moved, reminder]) {
        expect(dotOf(n.id), findsOneWidget);
      }
      expect(dotOf(explanation.id), findsNothing);

      FontWeight? weightOf(String id, String title) =>
          tester.widget<Text>(inTile(id, find.text(title))).style?.fontWeight;
      expect(
        weightOf(summary.id, he.notificationsTitleSummaryReady),
        FontWeight.w800,
      );
      expect(
        weightOf(explanation.id, he.notificationsTitleExplanationReady),
        FontWeight.w500,
      );
    });

    testWidgets('the banner says notifications are in the app only', (
      tester,
    ) async {
      await pumpNotifications(tester, StubNotifications(items: all));
      final banner = find.byKey(bannerKey);
      expect(banner, findsOneWidget);
      expect(
        find.descendant(
          of: banner,
          matching: find.text(he.notificationsPermissionTitle),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: banner,
          matching: find.text(he.notificationsPermissionBody),
        ),
        findsOneWidget,
      );
      // A banner only: nothing in it asks for a permission.
      expect(
        find.descendant(of: banner, matching: find.byType(ButtonStyleButton)),
        findsNothing,
      );
      expect(
        find.descendant(of: banner, matching: find.byType(InkWell)),
        findsNothing,
      );
      // Above the list.
      expect(
        tester.getTopLeft(banner).dy,
        lessThan(tester.getTopLeft(tile(summary.id)).dy),
      );

      await tester.scrollUntilVisible(find.byType(DemoModeNotice), 300);
      expect(find.text(he.notificationsDemoBody), findsOneWidget);
    });

    testWidgets('a new notification shows at the top at once', (tester) async {
      final repository = StubNotifications(items: all);
      await pumpNotifications(tester, repository);
      repository.add(freshExplanation);
      await settle(tester);

      expect(
        tester.getTopLeft(tile(freshExplanation.id)).dy,
        lessThan(tester.getTopLeft(tile(summary.id)).dy),
      );
      expect(
        inTile(freshExplanation.id, find.text(he.notificationsTimeMinutes(2))),
        findsOneWidget,
      );
      expect(find.text(he.notificationsUnreadCount(4)), findsOneWidget);
      expect(repository.watches, 1);
    });

    testWidgets('the time moves on while the screen is open', (tester) async {
      var now = kNow;
      await pumpNotifications(
        tester,
        StubNotifications(items: [summary]),
        clock: () => now,
      );
      expect(find.text(he.notificationsTimeMinutes(5)), findsOneWidget);

      now = now.add(const Duration(minutes: 1));
      await tester.pump(const Duration(minutes: 1));
      expect(find.text(he.notificationsTimeMinutes(6)), findsOneWidget);
    });
  });

  group('when it arrived', () {
    String ago(Duration passed) =>
        notificationTime(he, kNow.subtract(passed), kNow);
    String atTime(DateTime at) => notificationTime(he, at, kNow);

    test('minutes and hours, in Hebrew', () {
      expect(ago(Duration.zero), 'עכשיו');
      expect(ago(const Duration(seconds: 59)), 'עכשיו');
      expect(ago(const Duration(minutes: 1)), 'לפני דקה');
      expect(ago(const Duration(minutes: 5)), 'לפני 5 דקות');
      expect(ago(const Duration(minutes: 59)), 'לפני 59 דקות');
      expect(ago(const Duration(hours: 1)), 'לפני שעה');
      expect(ago(const Duration(hours: 2, minutes: 30)), 'לפני שעתיים');
      expect(ago(const Duration(hours: 11, minutes: 59)), 'לפני 11 שעות');
    });

    test('yesterday, days, and the date after a week', () {
      expect(
        atTime(DateTime(2026, 12, 13, 23, 5)),
        'אתמול, ${ltrIsolate('23:05')}',
      );
      expect(atTime(DateTime(2026, 12, 12, 9)), 'לפני יומיים');
      expect(atTime(DateTime(2026, 12, 8, 9)), 'לפני 6 ימים');
      expect(atTime(DateTime(2026, 12, 7, 23)), ltrIsolate('07.12'));
    });

    test('just after midnight, a few minutes ago is not "yesterday"', () {
      final night = DateTime(2026, 12, 14, 0, 20);
      expect(
        notificationTime(he, DateTime(2026, 12, 13, 23, 50), night),
        'לפני 30 דקות',
      );
      expect(
        notificationTime(he, DateTime(2026, 12, 13, 22, 10), night),
        'אתמול, ${ltrIsolate('22:10')}',
      );
    });

    test('a clock that is behind shows "now"', () {
      expect(atTime(kNow.add(const Duration(minutes: 3))), 'עכשיו');
    });

    test('in English', () {
      expect(
        notificationTime(en, kNow.subtract(const Duration(hours: 2)), kNow),
        '2 hours ago',
      );
      expect(
        notificationTime(en, DateTime(2026, 12, 13, 18), kNow),
        'Yesterday, ${ltrIsolate('18:00')}',
      );
    });
  });

  group('the detail line', () {
    test('dates are isolated; the change stays on one line', () {
      expect(
        notificationDetail('מטלה 2 · מבני נתונים · 12.12 ← 15.12'),
        'מטלה 2 · מבני נתונים · '
        '${ltrIsolate('12.12')}\u00A0←\u00A0${ltrIsolate('15.12')}',
      );
      expect(
        notificationDetail('Assignment 2 · 12.12 → 15.12'),
        '${ltrIsolate('Assignment 2')} · '
        '${ltrIsolate('12.12')}\u00A0→\u00A0${ltrIsolate('15.12')}',
      );
      // Nothing else changes.
      expect(
        notificationDetail('מבני נתונים · הרצאה 5'),
        'מבני נתונים · הרצאה 5',
      );
    });

    testWidgets('at 320 px the old and the new date share a line', (
      tester,
    ) async {
      await pumpNotifications(
        tester,
        StubNotifications(items: [moved]),
        size: const Size(320, 640),
      );
      final detail = find.text(detailOf(moved));
      final box = tester.renderObject<RenderParagraph>(
        find.descendant(of: detail, matching: find.byType(RichText)),
      );
      final text = box.text.toPlainText();
      final old = text.indexOf('12.12');
      final now = text.indexOf('15.12');
      // Both dates' boxes are on the same line.
      final a = box.getBoxesForSelection(
        TextSelection(baseOffset: old, extentOffset: old + 5),
      );
      final b = box.getBoxesForSelection(
        TextSelection(baseOffset: now, extentOffset: now + 5),
      );
      expect(a.first.top, b.first.top);
    });
  });

  group('a tap marks it read and opens what it is about (FR-15)', () {
    testWidgets('"ההסבר מוכן" → that lecture\'s explanations (S-9)', (
      tester,
    ) async {
      final repository = StubNotifications(items: [...all, freshExplanation]);
      final opened = await pumpNotifications(tester, repository);

      await tapInList(tester, tile(freshExplanation.id));
      expect(repository.reads, [freshExplanation.id]);
      expect(opened.practice, ['lecture-ds-6']);
      expect(dotOf(freshExplanation.id), findsNothing);
      expect(find.text(he.notificationsUnreadCount(3)), findsOneWidget);
    });

    testWidgets('a summary → S-7 of its lecture', (tester) async {
      final repository = StubNotifications(items: all);
      final opened = await pumpNotifications(tester, repository);

      await tapInList(tester, tile(summary.id));
      expect(repository.reads, [summary.id]);
      expect(opened.summaries, ['lecture-ds-7']);
      expect(opened.practice, isEmpty);
    });

    testWidgets('a reminder or a moved deadline → the assignments', (
      tester,
    ) async {
      final repository = StubNotifications(items: all);
      final opened = await pumpNotifications(tester, repository);

      await tapInList(tester, tile(reminder.id));
      await tapInList(tester, tile(moved.id));
      expect(repository.reads, [reminder.id, moved.id]);
      expect(opened.assignments, 2);
      expect(find.text(he.notificationsUnreadCount(1)), findsOneWidget);
    });

    testWidgets('one already read only opens', (tester) async {
      final repository = StubNotifications(items: all);
      final opened = await pumpNotifications(tester, repository);

      await tapInList(tester, tile(explanation.id));
      expect(repository.reads, isEmpty);
      expect(opened.practice, ['lecture-ds-5']);
    });

    testWidgets('one with nothing to open is only marked read', (tester) async {
      final bare = notification(
        'n-bare',
        NotificationType.moodleChange,
        at: DateTime(2026, 12, 14, 9),
        text: 'מבני נתונים',
      );
      final repository = StubNotifications(items: [bare]);
      final opened = await pumpNotifications(tester, repository);

      await tapInList(tester, tile(bare.id));
      expect(repository.reads, [bare.id]);
      expect(opened.assignments, 0);
      expect(dotOf(bare.id), findsNothing);
    });

    testWidgets('marking fails: it opens anyway and says so', (tester) async {
      final repository = StubNotifications(
        items: all,
        markReadError: const DomainError(DomainErrorKind.network),
      );
      final opened = await pumpNotifications(tester, repository);

      await tapInList(tester, tile(moved.id));
      expect(opened.assignments, 1);
      expect(inSnackBar(he.notificationsMarkReadFailed), findsOneWidget);
      expect(dotOf(moved.id), findsOneWidget);
    });
  });

  group('"לסמן הכול כנקרא" (FR-15)', () {
    testWidgets('marks every one read; the button goes away', (tester) async {
      final repository = StubNotifications(items: all);
      await pumpNotifications(tester, repository);

      await tapInList(tester, find.byKey(markAllKey));
      expect(repository.markAlls, 1);
      expect(
        find.byKey(const ValueKey('notifications.unread-dot')),
        findsNothing,
      );
      expect(find.text(he.notificationsUnreadCount(0)), findsOneWidget);
      expect(find.byKey(markAllKey), findsNothing);
      // The list stays, read.
      expect(tile(summary.id), findsOneWidget);
    });

    testWidgets('not offered when every one is read', (tester) async {
      await pumpNotifications(tester, StubNotifications(items: [explanation]));
      expect(find.text(he.notificationsUnreadCount(0)), findsOneWidget);
      expect(find.byKey(markAllKey), findsNothing);
    });

    testWidgets('one request at a time', (tester) async {
      final repository = StubNotifications(items: all)..gate = Completer();
      await pumpNotifications(tester, repository);

      await tapInList(tester, find.byKey(markAllKey));
      expect(
        tester.widget<TextButton>(find.byKey(markAllKey)).onPressed,
        isNull,
      );
      await tester.tap(find.byKey(markAllKey), warnIfMissed: false);
      await settle(tester);
      expect(repository.markAlls, 1);

      repository.gate!.complete();
      await settle(tester);
      expect(find.byKey(markAllKey), findsNothing);
    });

    testWidgets('fails: says so; the button works again', (tester) async {
      final repository = StubNotifications(
        items: all,
        markAllError: const DomainError(DomainErrorKind.network),
      );
      await pumpNotifications(tester, repository);

      await tapInList(tester, find.byKey(markAllKey));
      expect(inSnackBar(he.notificationsMarkAllFailed), findsOneWidget);
      expect(find.text(he.notificationsUnreadCount(3)), findsOneWidget);
      expect(
        tester.widget<TextButton>(find.byKey(markAllKey)).onPressed,
        isNotNull,
      );
    });
  });

  group('every state', () {
    testWidgets('loading', (tester) async {
      await pumpNotifications(
        tester,
        StubNotifications(snapshots: [const Loading()]),
      );
      expect(find.byType(AheadLoadingState), findsOneWidget);
      expect(find.byKey(bannerKey), findsNothing);
    });

    testWidgets('empty: what will show here; the banner stays', (tester) async {
      await pumpNotifications(tester, StubNotifications());
      expect(find.text(he.notificationsEmptyTitle), findsOneWidget);
      expect(find.text(he.notificationsEmptyBody), findsOneWidget);
      expect(find.byKey(bannerKey), findsOneWidget);
      expect(find.byKey(markAllKey), findsNothing);
      expect(find.text(he.notificationsUnreadCount(0)), findsNothing);
      await tester.scrollUntilVisible(find.byType(DemoModeNotice), 300);
      expect(find.byType(DemoModeNotice), findsOneWidget);
    });

    testWidgets('failed: "לנסות שוב" asks again', (tester) async {
      final repository = StubNotifications(
        items: all,
        snapshots: [const Failed(DomainError(DomainErrorKind.network))],
      );
      await pumpNotifications(tester, repository);
      expect(find.byType(AheadErrorState), findsOneWidget);

      await tester.tap(find.text(he.retryAction));
      await settle(tester);
      expect(repository.watches, 2);
      expect(tile(summary.id), findsOneWidget);
    });

    testWidgets('offline: the list with when it was last updated', (
      tester,
    ) async {
      await pumpNotifications(
        tester,
        StubNotifications(items: all, offline: true),
      );
      expect(find.byType(AheadOfflineBanner), findsOneWidget);
      expect(tile(summary.id), findsOneWidget);
    });
  });

  group('accessibility (NFR-8)', () {
    testWidgets('meets the tap target and contrast guidelines', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpNotifications(tester, StubNotifications(items: all));
      await checkGuidelines(tester);
      semantics.dispose();
    });

    testWidgets('empty state meets the guidelines', (tester) async {
      final semantics = tester.ensureSemantics();
      await pumpNotifications(tester, StubNotifications());
      await checkGuidelines(tester);
      semantics.dispose();
    });

    testWidgets('each notification is one button that says it all', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpNotifications(tester, StubNotifications(items: all));
      expect(
        tester.getSemantics(tile(summary.id)),
        isSemantics(
          label: labelOf(
            summary,
            he.notificationsTitleSummaryReady,
            he.notificationsTimeMinutes(5),
          ),
          isButton: true,
          hasTapAction: true,
        ),
      );
      await tester.ensureVisible(tile(explanation.id));
      expect(
        tester.getSemantics(tile(explanation.id)),
        isSemantics(
          label: labelOf(
            explanation,
            he.notificationsTitleExplanationReady,
            ltrIsolate('07.12'),
          ),
          isButton: true,
          hasTapAction: true,
        ),
      );
      semantics.dispose();
    });

    testWidgets('the count is a heading; banner and button are named', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();
      await pumpNotifications(tester, StubNotifications(items: all));
      expect(
        tester
            .getSemantics(find.text(he.notificationsUnreadCount(3)))
            .flagsCollection
            .isHeader,
        isTrue,
      );
      expect(
        find.bySemanticsLabel(
          '${he.notificationsPermissionTitle}. '
          '${he.notificationsPermissionBody}',
        ),
        findsOneWidget,
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel(he.notificationsMarkAllRead)),
        isSemantics(
          label: he.notificationsMarkAllRead,
          isButton: true,
          hasTapAction: true,
        ),
      );
      semantics.dispose();
    });

    for (final size in [kPhoneSize, const Size(320, 640)]) {
      testWidgets('200% text at ${size.width.toInt()} px: nothing clipped', (
        tester,
      ) async {
        useTextScale(tester, 2);
        await pumpNotifications(
          tester,
          StubNotifications(items: all),
          size: size,
        );
        expect(tester.takeException(), isNull);
        await tester.scrollUntilVisible(find.byType(DemoModeNotice), 300);
        expect(tester.takeException(), isNull);
        await tester.scrollUntilVisible(find.byKey(markAllKey), -300);
        await tapInList(tester, find.byKey(markAllKey));
        expect(find.byKey(markAllKey, skipOffstage: false), findsNothing);
        // The count is above the button: scroll back up to it.
        final none = find.text(he.notificationsUnreadCount(0));
        await tester.scrollUntilVisible(none, -300);
        expect(none, findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('English (LTR): titles, times and the button', (tester) async {
      await pumpNotifications(
        tester,
        StubNotifications(items: all),
        locale: const Locale('en'),
      );
      expect(find.text(en.screenNotifications), findsOneWidget);
      expect(find.text(en.notificationsTitleSummaryReady), findsOneWidget);
      expect(find.text(en.notificationsTimeMinutes(5)), findsOneWidget);
      expect(find.text(en.notificationsUnreadCount(3)), findsOneWidget);
      expect(find.text(en.notificationsMarkAllRead), findsOneWidget);
      expect(find.text(en.notificationsPermissionTitle), findsOneWidget);
      expect(
        Directionality.of(tester.element(tile(summary.id))),
        TextDirection.ltr,
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('the detail keeps its own direction', () {
    testWidgets('Hebrew detail in the English app reads right to left', (
      tester,
    ) async {
      await pumpNotifications(
        tester,
        StubNotifications(items: [moved]),
        locale: const Locale('en'),
      );
      final detail = tester.widget<Text>(find.text(detailOf(moved)));
      expect(detail.textDirection, TextDirection.rtl);
      // At the start of the card, beside the icon.
      expect(detail.textAlign, TextAlign.left);
    });

    testWidgets('English detail in the Hebrew app reads left to right', (
      tester,
    ) async {
      final english = notification(
        'n-english',
        NotificationType.summaryReady,
        at: DateTime(2026, 12, 14, 11),
        text: 'Operating Systems · Lecture 4',
        target: 'lecture-os-4',
      );
      await pumpNotifications(tester, StubNotifications(items: [english]));
      final shown = find.text(detailOf(english));
      final detail = tester.widget<Text>(shown);
      expect(detail.textDirection, TextDirection.ltr);
      expect(detail.textAlign, TextAlign.right);
      // Beside the title, at the right of the card.
      final title = find.text(he.notificationsTitleSummaryReady);
      expect(
        (tester.getTopRight(shown).dx - tester.getTopRight(title).dx).abs(),
        lessThan(1),
      );
    });
  });
}
