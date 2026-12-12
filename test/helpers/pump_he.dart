import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/core/l10n/generated/app_localizations.dart';
import 'package:ahead/core/theme/app_theme.dart';

/// Phone-sized logical surface used by widget and golden tests.
const Size kPhoneSize = Size(360, 760);

/// Sets a phone-sized test view (DPR 1) and resets it after the test.
void usePhoneView(WidgetTester tester, {Size size = kPhoneSize}) {
  tester.view
    ..physicalSize = size
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Sets the system text scale (e.g. 2.0 for the NFR-8 200% check).
void useTextScale(WidgetTester tester, double scale) {
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// Pumps [child] inside a Hebrew (RTL) MaterialApp with the ahead theme,
/// in a scrollable page so vertical growth at large text scale is allowed.
Future<void> pumpHe(
  WidgetTester tester,
  Widget child, {
  Locale locale = const Locale('he'),
}) async {
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AheadTheme.light(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: Scaffold(body: SingleChildScrollView(child: child)),
    ),
  );
  // Fixed frames instead of pumpAndSettle: the loading spinner animates
  // forever, so the tree never "settles".
  await tester.pump(const Duration(milliseconds: 500));
}

/// Pumps a full [screen] (one that brings its own `Scaffold`) as the home of
/// a Hebrew (RTL) MaterialApp with the ahead theme.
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
  await tester.pump();
}
