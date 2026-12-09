@Tags(['golden'])
library;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/pump_he.dart';
import 'widget_gallery.dart';

/// Goldens for the core design-system widgets in Hebrew (RTL).
/// Regenerate after an intended visual change:
///   flutter test --update-goldens --tags golden
void main() {
  testWidgets('core widgets, Hebrew, 100% text', (tester) async {
    usePhoneView(tester, size: const Size(360, 1100));
    await pumpHe(
      tester,
      const RepaintBoundary(child: CoreWidgetGallery(includeDisabled: true)),
    );

    await expectLater(
      find.byType(CoreWidgetGallery),
      matchesGoldenFile('goldens/core_widgets_he.png'),
    );
  });

  testWidgets('core widgets, Hebrew, 200% text', (tester) async {
    useTextScale(tester, 2);
    usePhoneView(tester, size: const Size(360, 2000));
    await pumpHe(
      tester,
      const RepaintBoundary(child: CoreWidgetGallery(includeDisabled: true)),
    );

    await expectLater(
      find.byType(CoreWidgetGallery),
      matchesGoldenFile('goldens/core_widgets_he_200.png'),
    );
  });
}
