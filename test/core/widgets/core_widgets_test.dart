import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ahead/core/widgets/widgets.dart';

import '../../helpers/pump_he.dart';
import 'widget_gallery.dart';

void main() {
  group('core widgets in Hebrew', () {
    testWidgets('render right-to-left with localized default texts', (
      tester,
    ) async {
      usePhoneView(tester);
      await pumpHe(tester, const CoreWidgetGallery());

      final context = tester.element(find.byType(AheadListTile));
      expect(Directionality.of(context), TextDirection.rtl);
      expect(find.text('נוצר על ידי AI'), findsOneWidget);
      expect(find.text('טוען…'), findsOneWidget);
      expect(find.text('אין כאן כלום עדיין'), findsOneWidget);
      expect(find.text('משהו השתבש'), findsOneWidget);
      expect(find.text('לנסות שוב'), findsOneWidget);
      // Time is wrapped in LTR isolates inside the Hebrew sentence.
      expect(
        find.text('אין חיבור · עודכן לאחרונה \u206614:05\u2069'),
        findsOneWidget,
      );
    });

    testWidgets('offline bar time is always HH:MM (07:05, not 7:05)', (
      tester,
    ) async {
      usePhoneView(tester);
      await pumpHe(
        tester,
        AheadOfflineBanner(lastUpdated: DateTime(2026, 12, 14, 7, 5)),
      );
      expect(
        find.text('אין חיבור · עודכן לאחרונה \u206607:05\u2069'),
        findsOneWidget,
      );
    });

    testWidgets('list tile chevron points left (forward) in RTL', (
      tester,
    ) async {
      usePhoneView(tester);
      await pumpHe(tester, AheadListTile(title: 'קורס', onTap: () {}));

      final tile = tester.getRect(find.byType(ListTile));
      final chevron = tester.getRect(find.byIcon(Icons.chevron_right));
      expect(chevron.center.dx, lessThan(tile.center.dx));
    });

    testWidgets('retry calls back', (tester) async {
      var retried = 0;
      usePhoneView(tester);
      await pumpHe(tester, AheadErrorState(onRetry: () => retried++));
      await tester.tap(find.text('לנסות שוב'));
      expect(retried, 1);
    });
  });

  group('core widgets accessibility (NFR-8)', () {
    testWidgets('meet tap-target, label and contrast guidelines', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      usePhoneView(tester, size: const Size(360, 1400));
      await pumpHe(tester, const CoreWidgetGallery());

      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });

    testWidgets('AI label and card expose Hebrew semantics labels', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      usePhoneView(tester, size: const Size(360, 1400));
      await pumpHe(tester, const CoreWidgetGallery());

      expect(
        find.bySemanticsLabel('תוכן זה נוצר על ידי בינה מלאכותית'),
        findsOneWidget,
      );
      expect(
        find.bySemanticsLabel('מבני נתונים, היום בשעה 10:00'),
        findsOneWidget,
      );
      handle.dispose();
    });

    testWidgets('buttons are at least 48×48 dp', (tester) async {
      usePhoneView(tester, size: const Size(360, 1400));
      await pumpHe(tester, const CoreWidgetGallery(includeDisabled: true));

      for (final type in [FilledButton, OutlinedButton]) {
        for (final element in find.byType(type).evaluate()) {
          final size = tester.getSize(find.byWidget(element.widget));
          expect(size.width, greaterThanOrEqualTo(48));
          expect(size.height, greaterThanOrEqualTo(48));
        }
      }
    });

    testWidgets('render at 200% text scale without overflow', (tester) async {
      useTextScale(tester, 2);
      usePhoneView(tester, size: const Size(360, 2400));
      await pumpHe(tester, const CoreWidgetGallery(includeDisabled: true));

      expect(tester.takeException(), isNull);
      final title = tester.getSize(find.text('תרגיל 3 · אלגוריתמים'));
      expect(title.height, greaterThan(14 * 2), reason: 'text really scaled');
    });
  });
}
