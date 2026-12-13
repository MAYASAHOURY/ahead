import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_theme.dart';
import 'package:ahead/core/widgets/widgets.dart';
import 'package:ahead/domain/domain.dart';

import '../../fakes/fakes.dart';

/// Fictional test account (example.com, test-only password).
/// The Hebrew strings the app shows (gen-l10n, app_he.arb).
final AppLocalizations he = lookupAppLocalizations(const Locale('he'));

const testEmail = 'noa@example.com';
const testPassword = 'Ahead2026x';
final testUser = const AppUser(id: 'u-noa', email: testEmail, name: 'נועה');

FakeAuthRepository fakeAuthWithNoa({Duration latency = Duration.zero}) =>
    FakeAuthRepository(
      accounts: {testEmail: (password: testPassword, user: testUser)},
      latency: latency,
    );

/// Pumps [router] in the Hebrew (RTL) app theme: lets a feature test its own
/// exported routes without the central router in lib/app (owned by Dina).
Future<void> pumpRouterHe(WidgetTester tester, GoRouter router) async {
  addTearDown(router.dispose);
  await tester.pumpWidget(
    MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: AheadTheme.light(),
      locale: const Locale('he'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      routerConfig: router,
    ),
  );
  await tester.pumpAndSettle();
}

/// Pumps a full screen in the Hebrew (RTL) app theme.
Future<void> pumpScreenHe(WidgetTester tester, Widget screen) async {
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AheadTheme.light(),
      locale: const Locale('he'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: screen,
    ),
  );
  await tester.pump();
}

Finder field(String label) => find.widgetWithText(TextFormField, label);

Finder primaryButton(String label) => find.descendant(
  of: find.byType(AheadPrimaryButton),
  matching: find.text(label),
);

Future<void> enter(WidgetTester tester, String label, String text) async {
  await tester.ensureVisible(field(label));
  await tester.enterText(field(label), text);
}

Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
}

/// Lets the fake's (zero-length) delay timer fire and the screen rebuild.
Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 10));
  await tester.pump();
}
