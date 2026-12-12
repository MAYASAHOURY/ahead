import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/app/app.dart';

import 'helpers/pump_he.dart';

void main() {
  testWidgets('the app launches on My Day in Hebrew, right-to-left', (
    tester,
  ) async {
    usePhoneView(tester);
    await tester.pumpWidget(const AheadApp());
    await tester.pumpAndSettle();

    final context = tester.element(find.byType(NavigationBar));
    expect(Localizations.localeOf(context), const Locale('he'));
    expect(Directionality.of(context), TextDirection.rtl);
    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('היום שלי')),
      findsOneWidget,
    );
  });
}
