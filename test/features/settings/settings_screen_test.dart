import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/domain/domain.dart';
import 'package:ahead/features/settings/delete_data_screen.dart';
import 'package:ahead/features/settings/settings_screen.dart';

import '../../fakes/fakes.dart';
import '../auth/auth_test_helpers.dart';

void main() {
  late FakeAuthRepository auth;
  late FakeConnectionsRepository connections;
  late FakeSettingsRepository settings;

  setUp(() async {
    auth = fakeAuthWithNoa();
    connections = FakeConnectionsRepository();
    settings = FakeSettingsRepository(auth: auth, connections: connections);
  });
  tearDown(() async {
    await settings.dispose();
    await connections.dispose();
  });

  Future<void> signIn() async {
    await auth.signInWithEmail(email: testEmail, password: testPassword);
  }

  Future<void> connectMoodle() async {
    await connections.connectMoodle('noa-ok');
    await connections.importCourses(['moodle-101']);
  }

  group('SettingsScreen (S-10, FR-15, FR-3), Hebrew RTL', () {
    var connectTaps = 0;
    var deleteTaps = 0;

    Future<void> pumpSettings(WidgetTester tester) async {
      connectTaps = 0;
      deleteTaps = 0;
      await pumpScreenHe(
        tester,
        SettingsScreen(
          settings: settings,
          connections: connections,
          auth: auth,
          onConnectMoodle: () => connectTaps++,
          onDeleteData: () => deleteTaps++,
        ),
      );
      await settle(tester);
    }

    bool switchValue(WidgetTester tester, String title) => tester
        .widget<SwitchListTile>(find.widgetWithText(SwitchListTile, title))
        .value;

    testWidgets('normal: turning a type off is saved and survives sign-in', (
      tester,
    ) async {
      await tester.runAsync(signIn);
      await pumpSettings(tester);
      expect(switchValue(tester, he.settingsNotifyMoodleChanges), isTrue);

      await tapVisible(tester, find.text(he.settingsNotifyMoodleChanges));
      await settle(tester);
      expect(switchValue(tester, he.settingsNotifyMoodleChanges), isFalse);
      expect(auth.currentUser!.settings.notifyMoodleChanges, isFalse);
      expect(auth.currentUser!.settings.notifyAssignments, isTrue);

      await tester.runAsync(() async {
        await auth.signOut();
        await signIn();
      });
      expect(auth.currentUser!.settings.notifyMoodleChanges, isFalse);
    });

    testWidgets('error: offline save reverts the switch and says so', (
      tester,
    ) async {
      await tester.runAsync(signIn);
      settings.offline = true;
      await pumpSettings(tester);
      await tapVisible(tester, find.text(he.settingsNotifyAssignments));
      await settle(tester);
      expect(find.text(he.settingsSaveFailed), findsOneWidget);
      expect(switchValue(tester, he.settingsNotifyAssignments), isTrue);
      expect(auth.currentUser!.settings.notifyAssignments, isTrue);
    });

    testWidgets('not connected: shows status and opens the M2 connect flow', (
      tester,
    ) async {
      await tester.runAsync(signIn);
      await pumpSettings(tester);
      expect(find.text(he.settingsNotConnected), findsOneWidget);
      await tapVisible(tester, find.text(he.settingsConnectMoodle));
      expect(connectTaps, 1);
    });

    testWidgets('disconnect: cancel keeps Moodle, confirm disconnects', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await signIn();
        await connectMoodle();
      });
      await pumpSettings(tester);
      expect(find.textContaining('מחובר ·'), findsOneWidget);

      await tapVisible(tester, find.text(he.settingsDisconnect));
      await tester.pumpAndSettle();
      expect(find.text(he.settingsDisconnectTitle), findsOneWidget);
      await tester.tap(find.text(he.settingsCancel));
      await tester.pumpAndSettle();
      expect(connections.isMoodleConnected, isTrue);

      await tapVisible(tester, find.text(he.settingsDisconnect));
      await tester.pumpAndSettle();
      await tester.tap(find.text(he.settingsDisconnect).last);
      await tester.pumpAndSettle();
      await settle(tester);
      expect(connections.isMoodleConnected, isFalse);
      expect(connections.importedCourseIds, isEmpty);
      expect(find.text(he.settingsNotConnected), findsOneWidget);
    });

    testWidgets('disconnect error: Moodle stays connected and it says so', (
      tester,
    ) async {
      connections = _FailingDisconnect();
      settings = FakeSettingsRepository(auth: auth, connections: connections);
      await tester.runAsync(() async {
        await signIn();
        await connectMoodle();
      });
      await pumpSettings(tester);
      await tapVisible(tester, find.text(he.settingsDisconnect));
      await tester.pumpAndSettle();
      await tester.tap(find.text(he.settingsDisconnect).last);
      await tester.pumpAndSettle();
      expect(find.text(he.settingsDisconnectFailed), findsOneWidget);
      expect(connections.isMoodleConnected, isTrue);
      expect(find.textContaining('מחובר ·'), findsOneWidget);
    });

    testWidgets('account: sign-out and the delete entry point', (tester) async {
      await tester.runAsync(signIn);
      await pumpSettings(tester);
      await tapVisible(tester, find.text(he.settingsDeleteAll));
      expect(deleteTaps, 1);
      await tapVisible(tester, find.text(he.authSignOut));
      await settle(tester);
      expect(auth.currentUser, isNull);
    });

    testWidgets('accessibility and 200% text (NFR-8)', (tester) async {
      await tester.runAsync(() async {
        await signIn();
        await connectMoodle();
      });
      final handle = tester.ensureSemantics();
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpSettings(tester);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  });

  group('DeleteDataScreen (FR-17, US-7), Hebrew RTL', () {
    var deleted = 0;

    Future<void> pumpDelete(WidgetTester tester) async {
      deleted = 0;
      await pumpScreenHe(
        tester,
        DeleteDataScreen(settings: settings, onDeleted: () => deleted++),
      );
    }

    AheadButtonState button(WidgetTester tester) => AheadButtonState(
      tester,
      find.widgetWithText(FilledButton, he.settingsDeleteAction),
    );

    testWidgets('edge: disabled until "מחק" is typed exactly', (tester) async {
      await tester.runAsync(signIn);
      await pumpDelete(tester);
      expect(find.text(he.settingsDeleteDemoBody), findsOneWidget);
      expect(button(tester).enabled, isFalse);
      await tester.enterText(find.byType(TextField), 'מחיקה');
      await tester.pump();
      expect(button(tester).enabled, isFalse);
      await tester.enterText(find.byType(TextField), 'מחק');
      await tester.pump();
      expect(button(tester).enabled, isTrue);
    });

    testWidgets('normal: deletes account and data; sign-in then fails', (
      tester,
    ) async {
      await tester.runAsync(() async {
        await signIn();
        await connectMoodle();
      });
      await pumpDelete(tester);
      await tester.enterText(find.byType(TextField), 'מחק');
      await tester.pump();
      await tapVisible(tester, find.text(he.settingsDeleteAction));
      await settle(tester);

      expect(deleted, 1);
      expect(auth.currentUser, isNull);
      expect(connections.isMoodleConnected, isFalse);
      final again = await tester.runAsync(
        () => auth.signInWithEmail(email: testEmail, password: testPassword),
      );
      expect(again, isA<Err<AppUser>>());
    });

    testWidgets('error: offline → nothing deleted, still signed in', (
      tester,
    ) async {
      await tester.runAsync(signIn);
      settings.offline = true;
      await pumpDelete(tester);
      await tester.enterText(find.byType(TextField), 'מחק');
      await tester.pump();
      await tapVisible(tester, find.text(he.settingsDeleteAction));
      await settle(tester);
      expect(find.text(he.settingsDeleteOffline), findsOneWidget);
      expect(deleted, 0);
      expect(auth.currentUser, isNotNull);
    });

    testWidgets('accessibility and 200% text (NFR-8)', (tester) async {
      await tester.runAsync(signIn);
      final handle = tester.ensureSemantics();
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpDelete(tester);
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  });
}

/// Reads whether a FilledButton is enabled.
class AheadButtonState {
  AheadButtonState(this.tester, this.finder);
  final WidgetTester tester;
  final Finder finder;
  bool get enabled => tester.widget<ButtonStyleButton>(finder).enabled;
}

/// Moodle can't be disconnected now (no network).
class _FailingDisconnect extends FakeConnectionsRepository {
  @override
  Future<Result<void>> disconnect(ConnectionType type) async =>
      const Err(DomainError(DomainErrorKind.network));
}
