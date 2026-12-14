import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/core/widgets/widgets.dart';

import 'package:ahead/features/courses/connect_moodle_screen.dart';

import '../../fakes/fakes.dart';
import '../auth/auth_test_helpers.dart';

void main() {
  group('ConnectMoodleScreen (FR-2, US-1, PRD M2 US-M2-1/2), Hebrew RTL', () {
    late FakeConnectionsRepository connections;
    late FakeCoursesRepository courses;
    late int done;

    setUp(() {
      connections = FakeConnectionsRepository();
      courses = FakeCoursesRepository(connections: connections);
      done = 0;
    });
    tearDown(() async {
      await courses.dispose();
      await connections.dispose();
    });

    Future<void> pumpConnect(WidgetTester tester) => pumpScreenHe(
      tester,
      ConnectMoodleScreen(
        connections: connections,
        courses: courses,
        onDone: () => done++,
      ),
    );

    Future<void> check(WidgetTester tester, String token) async {
      await enter(tester, he.coursesTokenLabel, token);
      await tapVisible(tester, primaryButton(he.coursesCheckToken));
      await settle(tester);
    }

    testWidgets('normal: valid token → choose → import', (tester) async {
      await pumpConnect(tester);
      expect(
        find.text(
          he.coursesDemoBody('\u2066noa-ok\u2069', '\u2066noa-empty\u2069'),
        ),
        findsOneWidget,
      );
      await check(tester, 'noa-ok');

      expect(find.text(he.coursesChooseTitle), findsOneWidget);
      expect(find.text('מבני נתונים'), findsOneWidget);
      expect(find.text('מערכות הפעלה'), findsOneWidget);
      // Nothing selected yet: import is disabled.
      final importButton = primaryButton(he.coursesImportAction);
      AheadPrimaryButton button() => tester.widget<AheadPrimaryButton>(
        find.widgetWithText(AheadPrimaryButton, he.coursesImportAction),
      );
      expect(button().onPressed, isNull);

      await tapVisible(tester, find.text('מבני נתונים'));
      await tester.pump();
      expect(button().onPressed, isNotNull);
      expect(find.text(he.coursesSelectedCount(1)), findsOneWidget);
      await tapVisible(tester, importButton);
      await settle(tester);

      expect(done, 1);
      expect(connections.importedCourseIds, ['moodle-101']);
    });

    testWidgets('error: invalid token, nothing saved, field cleared', (
      tester,
    ) async {
      await pumpConnect(tester);
      await check(tester, 'not-a-real-token');
      expect(find.text(he.coursesTokenInvalid), findsOneWidget);
      expect(find.text(he.coursesTokenInvalidHelp), findsOneWidget);
      expect(find.text('not-a-real-token'), findsNothing);
      expect(connections.isMoodleConnected, isFalse);
      expect(connections.importedCourseIds, isEmpty);
    });

    testWidgets('edge: valid token without active courses → try again', (
      tester,
    ) async {
      await pumpConnect(tester);
      await check(tester, 'noa-empty');
      expect(find.text(he.coursesNoActiveCourses), findsOneWidget);
      await tapVisible(tester, find.text(he.coursesTryAgain));
      await tester.pump();
      expect(field(he.coursesTokenLabel), findsOneWidget);
    });

    testWidgets('edge: empty field sends no request', (tester) async {
      await pumpConnect(tester);
      await tapVisible(tester, primaryButton(he.coursesCheckToken));
      await settle(tester);
      expect(find.text(he.coursesTokenRequired), findsOneWidget);
      expect(find.text(he.coursesChooseTitle), findsNothing);
    });

    testWidgets('token is hidden by default and can be shown', (tester) async {
      await pumpConnect(tester);
      await settle(tester);
      TextField input() => tester.widget<TextField>(
        find.descendant(
          of: field(he.coursesTokenLabel),
          matching: find.byType(TextField),
        ),
      );
      expect(input().obscureText, isTrue);
      expect(input().textDirection, TextDirection.ltr);
      // Never offered to the phone's password manager.
      expect(input().autofillHints, isNull);
      await tapVisible(tester, find.byTooltip(he.coursesShowToken));
      await tester.pump();
      expect(input().obscureText, isFalse);
    });

    testWidgets('help explains how to get a token, never a password', (
      tester,
    ) async {
      await pumpConnect(tester);
      await tapVisible(tester, find.text(he.coursesHelpTitle));
      await tester.pumpAndSettle();
      expect(find.text(he.coursesHelpSteps), findsOneWidget);
      expect(find.textContaining('סיסמת'), findsWidgets); // "never asks for"
      expect(find.widgetWithText(TextFormField, 'סיסמה'), findsNothing);
    });

    testWidgets('accessibility: token step and choose step (NFR-8)', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await pumpConnect(tester);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      await check(tester, 'noa-ok');
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });

    testWidgets('200% text: no overflow (NFR-8)', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpConnect(tester);
      await check(tester, 'noa-ok');
      expect(tester.takeException(), isNull);
    });
  });
}
